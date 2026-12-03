#!/usr/bin/env python3
"""从 CI 内的临时 SonarQube 抓取项目总览截图与关键指标（Lab7 提交物：Sonar Dashboard 截图）。

流程：拉指标 → 用 API 把 admin 默认密码改掉（否则 UI 会一直停在强制改密页）→ Playwright 登录 → 打开项目总览 → 截图。
每一步都写进 docs/lab7/sonar-capture.log，失败时随 artifact 一起回捞，不用翻 Actions 日志。

产物：
    docs/lab7/sonar-dashboard.png     项目总览截图（含 Coverage / Quality Gate）
    docs/lab7/sonar-measures.json     关键指标快照，便于核对截图数字
    docs/lab7/sonar-capture.log       抓取过程日志
"""
import base64
import json
import os
import sys
import urllib.parse
import urllib.request

BASE = os.environ.get("SONAR_HOST_URL", "http://localhost:9000").rstrip("/")
KEY = os.environ.get("SONAR_PROJECT_KEY", "campus-overflow")
TOKEN = os.environ.get("SONAR_TOKEN_LOCAL", "")
OUT_PNG = os.environ.get("SONAR_SHOT_PATH", "docs/lab7/sonar-dashboard.png")
OUT_JSON = os.environ.get("SONAR_MEASURES_PATH", "docs/lab7/sonar-measures.json")
OUT_LOG = os.environ.get("SONAR_CAPTURE_LOG", "docs/lab7/sonar-capture.log")

NEW_PWD = "Admin@2026Lab7"

METRICS = ",".join([
    "alert_status", "coverage", "line_coverage", "branch_coverage",
    "bugs", "vulnerabilities", "code_smells", "ncloc",
    "new_coverage", "new_bugs", "new_vulnerabilities",
])

_lines = []


def log(msg):
    print(msg)
    _lines.append(str(msg))


def dump_log():
    os.makedirs(os.path.dirname(OUT_LOG), exist_ok=True)
    with open(OUT_LOG, "w", encoding="utf-8") as fh:
        fh.write("\n".join(_lines) + "\n")


def api(path, data=None, auth_header=None):
    body = urllib.parse.urlencode(data).encode() if data is not None else None
    req = urllib.request.Request(BASE + path, data=body, method="POST" if body else "GET")
    if auth_header:
        req.add_header("Authorization", auth_header)
    with urllib.request.urlopen(req, timeout=120) as resp:
        return resp.read().decode("utf-8", "replace")


def bearer():
    return "Bearer " + TOKEN if TOKEN else None


def fetch_measures():
    payload = json.loads(api("/api/measures/component?component=%s&metricKeys=%s" % (KEY, METRICS), auth_header=bearer()))
    values = {m["metric"]: m.get("value") for m in payload["component"]["measures"]}
    with open(OUT_JSON, "w", encoding="utf-8") as fh:
        json.dump({"project": KEY, "measures": values}, fh, ensure_ascii=False, indent=2)
    log("指标快照: " + json.dumps(values, ensure_ascii=False))
    return values


def change_admin_password():
    """把默认 admin/admin 改掉：UI 登录后若仍用默认密码，SonarQube 会锁在 /account/reset_password。"""
    try:
        api("/api/users/change_password",
            {"login": "admin", "previousPassword": "admin", "password": NEW_PWD},
            auth_header="Basic " + base64.b64encode(b"admin:admin").decode())
        log("API 改密成功（admin 默认密码已更新）")
        return True
    except Exception as exc:  # noqa: BLE001
        log("API 改密失败: %r" % (exc,))
        return False


def input_names(page):
    try:
        return page.eval_on_selector_all("input", "els => els.map(e => e.name || e.type)")
    except Exception:  # noqa: BLE001
        return []


def do_login(page, password):
    page.goto(BASE + "/sessions/new", wait_until="domcontentloaded", timeout=60000)
    page.wait_for_timeout(1500)
    if page.locator("input[name='login']").count():
        page.fill("input[name='login']", "admin")
        page.fill("input[name='password']", password)
        page.locator("button:has-text('Log in'), button[type='submit']").first.click()
        page.wait_for_timeout(4500)
    log("登录后 url=%s inputs=%s" % (page.url, input_names(page)))


def handle_reset_password(page):
    """极端兜底：万一还停在改密页，按可见字段填一遍。"""
    old = page.locator("input[name='old_password']")
    if not old.count():
        return False
    old.fill("admin")
    visible_pwds = page.locator("input[name='password']:visible")
    for i in range(visible_pwds.count()):
        visible_pwds.nth(i).fill(NEW_PWD)
    page.locator("button:has-text('Update')").first.click()
    page.wait_for_timeout(5000)
    log("改密页提交后 url=%s" % page.url)
    return True


def open_overview(page):
    """打开项目总览；判据用 DOM 里的层级信号，不看正文前几百字（导航文案会抢先占满）。"""
    for path in ("/project/overview?id=%s" % KEY, "/dashboard?id=%s" % KEY):
        try:
            page.goto(BASE + path, wait_until="domcontentloaded", timeout=60000)
            page.wait_for_load_state("networkidle", timeout=30000)
        except Exception as exc:  # noqa: BLE001
            log("页面加载等待超时: %r" % (exc,))
        log("打开 %s → url=%s" % (path, page.url))
        if page.locator("input[name='login']").count() or page.locator("input[name='old_password']").count():
            return False
        if page.locator("text=Quality gate").count() or page.locator("text=Overall Code").count():
            return True
    return False


def switch_to_overall(page):
    """总览默认停在 New Code 页；Lab7 截图要看整体代码的覆盖率与门禁，所以切到 Overall Code。"""
    try:
        if page.locator("button:has-text('Dismiss')").count():
            page.locator("button:has-text('Dismiss')").first.click()
            page.wait_for_timeout(800)
    except Exception:  # noqa: BLE001
        pass
    tab = page.locator("text=Overall Code").first
    if tab.count():
        tab.click()
        page.wait_for_timeout(3000)
        log("已切到 Overall Code 页签")


def main():
    values = None
    try:
        values = fetch_measures()
    except Exception as exc:  # noqa: BLE001
        log("拉取指标失败: %r" % (exc,))
    if not values or values.get("coverage") is None:
        log("项目尚无覆盖率数据（扫描未完成或未导入 JaCoCo），不生成截图")
        dump_log()
        return 1

    pwd_changed = change_admin_password()

    from playwright.sync_api import sync_playwright

    body = ""
    with sync_playwright() as pw:
        browser = pw.chromium.launch(args=["--no-sandbox"])
        page = browser.new_context(viewport={"width": 1680, "height": 1050}, device_scale_factor=1).new_page()

        # SonarQube 新版默认不允许匿名浏览，直接登录；登录用改过的密码
        do_login(page, NEW_PWD if pwd_changed else "admin")
        handle_reset_password(page)

        if not open_overview(page):
            # 改密后会话失效时，再用新密码登一次
            do_login(page, NEW_PWD)
            handle_reset_password(page)
            open_overview(page)

        switch_to_overall(page)
        body = page.inner_text("body")
        log("最终 url=%s 标题=%s 含 Coverage=%s" % (page.url, page.title(), "Coverage" in body))
        os.makedirs(os.path.dirname(OUT_PNG), exist_ok=True)
        page.screenshot(path=OUT_PNG, full_page=False)
        log("截图已保存: %s" % OUT_PNG)
        browser.close()

    dump_log()
    if "Coverage" not in body and "Quality gate" not in body:
        log("截图不是项目总览，本次无效")
        return 1
    log("覆盖率=%s 质量门=%s" % (values.get("coverage"), values.get("alert_status")))
    return 0


if __name__ == "__main__":
    try:
        code = main()
    except Exception:  # noqa: BLE001
        import traceback
        log(traceback.format_exc())
        dump_log()
        raise
    sys.exit(code)
