#!/usr/bin/env python3
"""从 CI 内的临时 SonarQube 抓取项目总览截图与关键指标（Lab7 提交物：Sonar Dashboard 截图）。

流程：拉指标 → 把项目设为 public（免登录）→ Playwright 打开项目总览 → 必要时登录（含首次强制改密）→ 截图。
每一步都写进 docs/lab7/sonar-capture.log，失败时随 artifact 一起回捞，不用翻 Actions 日志。

产物：
    docs/lab7/sonar-dashboard.png     项目总览截图（含 Coverage / Quality Gate）
    docs/lab7/sonar-measures.json     关键指标快照，便于核对截图数字
    docs/lab7/sonar-capture.log       抓取过程日志
"""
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


def make_public():
    """项目设为 public 后可匿名打开总览（SonarQube 默认不强制登录）。成功与否只记录，不阻断。"""
    try:
        api("/api/projects/update_visibility", {"project": KEY, "visibility": "public"}, auth_header=bearer())
        log("项目可见性已设为 public")
        return
    except Exception as exc:  # noqa: BLE001
        log("update_visibility 失败: %r" % (exc,))
    try:
        api("/api/projects/update_visibility?project=%s&visibility=public" % KEY, auth_header=bearer())
        log("项目可见性已设为 public（query 形式）")
    except Exception as exc:  # noqa: BLE001
        log("设为 public 失败: %r" % (exc,))


def input_names(page):
    try:
        return page.eval_on_selector_all("input", "els => els.map(e => e.name || e.type)")
    except Exception:  # noqa: BLE001
        return []


NEW_PWD = "Admin@2026Lab7"


def login_flow(page):
    """登录 → 首次强制改密页（/account/reset_password，字段 old_password + 两个 password）→ 回总览。"""
    page.goto(BASE + "/sessions/new", wait_until="domcontentloaded", timeout=60000)
    page.wait_for_timeout(1500)
    log("登录页 url=%s inputs=%s" % (page.url, input_names(page)))

    if page.locator("input[name='login']").count():
        page.fill("input[name='login']", "admin")
        page.fill("input[name='password']", "admin")
        page.locator("button:has-text('Log in'), button[type='submit']").first.click()
        page.wait_for_timeout(4000)
        log("提交登录后 url=%s inputs=%s" % (page.url, input_names(page)))

    if page.locator("input[name='old_password']").count():
        page.fill("input[name='old_password']", "admin")
        pwds = page.locator("input[name='password']")
        pwds.nth(0).fill(NEW_PWD)
        pwds.nth(1).fill(NEW_PWD)
        page.locator("button:has-text('Update')").first.click()
        page.wait_for_timeout(5000)
        log("提交改密后 url=%s inputs=%s" % (page.url, input_names(page)))

    # 改密后会话可能失效，需要再用新密码登录一次
    if "sessions/new" in page.url:
        page.fill("input[name='login']", "admin")
        page.fill("input[name='password']", NEW_PWD)
        page.locator("button:has-text('Log in'), button[type='submit']").first.click()
        page.wait_for_timeout(4000)
        log("新密码登录后 url=%s inputs=%s" % (page.url, input_names(page)))


def open_overview(page):
    for path in ("/project/overview?id=%s" % KEY, "/dashboard?id=%s" % KEY):
        try:
            page.goto(BASE + path, wait_until="domcontentloaded", timeout=60000)
            page.wait_for_load_state("networkidle", timeout=30000)
        except Exception as exc:  # noqa: BLE001
            log("页面加载等待超时: %r" % (exc,))
        body = page.inner_text("body")[:400].replace("\n", " | ")
        log("打开 %s → url=%s inputs=%s text=%s" % (path, page.url, input_names(page), body))
        if page.locator("input[name='login']").count() or page.locator("input[name='old_password'], input[name='oldPassword']").count() or "reset_password" in page.url:
            return False
        if page.locator("text=Coverage").count() or page.locator("text=Quality Gate").count():
            return True
    return page.locator("text=Coverage").count() > 0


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

    make_public()

    from playwright.sync_api import sync_playwright

    with sync_playwright() as pw:
        browser = pw.chromium.launch(args=["--no-sandbox"])
        page = browser.new_context(viewport={"width": 1680, "height": 1050}, device_scale_factor=1).new_page()

        ok = open_overview(page)
        if not ok:
            log("总览页要求登录，走登录流程")
            login_flow(page)
            ok = open_overview(page)

        body = page.inner_text("body") if ok else ""
        log("最终 url=%s 标题=%s 含 Coverage=%s" % (page.url, page.title(), "Coverage" in body))
        os.makedirs(os.path.dirname(OUT_PNG), exist_ok=True)
        page.screenshot(path=OUT_PNG, full_page=False)
        log("截图已保存: %s (%d 字节)" % (OUT_PNG, os.path.getsize(OUT_PNG)))
        browser.close()

    dump_log()
    if "Coverage" not in body:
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
