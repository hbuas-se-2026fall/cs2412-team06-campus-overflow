#!/usr/bin/env python3
"""从 CI 内的临时 SonarQube 抓取项目总览截图与关键指标（Lab7 提交物：Sonar Dashboard 截图）。

用法（在仓库根目录、SonarQube 已跑完分析后执行）：
    SONAR_TOKEN_LOCAL=xxx python3 scripts/ci/capture_sonar_dashboard.py

产物：
    docs/lab7/sonar-dashboard.png     项目总览截图（含 Coverage / Quality Gate）
    docs/lab7/sonar-measures.json     关键指标快照，便于核对截图数字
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

METRICS = ",".join([
    "alert_status", "coverage", "line_coverage", "branch_coverage",
    "bugs", "vulnerabilities", "code_smells", "ncloc",
    "new_coverage", "new_bugs", "new_vulnerabilities",
])


def _request(path, data=None, auth_header=None, method=None):
    url = BASE + path
    body = urllib.parse.urlencode(data).encode() if data is not None else None
    req = urllib.request.Request(url, data=body, method=method or ("POST" if body else "GET"))
    if auth_header:
        req.add_header("Authorization", auth_header)
    with urllib.request.urlopen(req, timeout=120) as resp:
        return resp.read().decode("utf-8", "replace"), resp.headers.get_all("Set-Cookie") or []


def bearer():
    return "Bearer " + TOKEN if TOKEN else None


def fetch_measures():
    raw, _ = _request("/api/measures/component?component=%s&metricKeys=%s" % (KEY, METRICS), auth_header=bearer())
    payload = json.loads(raw)
    values = {m["metric"]: m.get("value") for m in payload["component"]["measures"]}
    with open(OUT_JSON, "w", encoding="utf-8") as fh:
        json.dump({"project": KEY, "measures": values}, fh, ensure_ascii=False, indent=2)
    print("指标快照:", json.dumps(values, ensure_ascii=False))
    return values


def make_public():
    """匿名可读即可免登录截图；失败不影响后续登录兜底。"""
    try:
        _request("/api/projects/update_visibility?project=%s&visibility=public" % KEY, auth_header=bearer())
        print("项目已设为 public")
    except Exception as exc:  # noqa: BLE001
        print("设为 public 失败（继续尝试登录）:", exc)


def ui_login(page):
    """兜底：走登录页表单；新版首次登录会强制改密（Old Password / Password / Confirm Password），一并处理。"""
    page.goto(BASE + "/sessions/new", wait_until="domcontentloaded")
    page.wait_for_timeout(2000)
    if page.locator("input[name='login']").count():
        page.fill("input[name='login']", "admin")
        page.fill("input[name='password']", "admin")
        page.locator("button[type='submit'], input[type='submit']").first.click()
        page.wait_for_timeout(4000)
    if page.locator("input[name='oldPassword']").count() or "change-password" in page.url:
        new_pwd = "Admin@2026Lab7"
        page.fill("input[name='oldPassword']", "admin")
        page.fill("input[name='password']", new_pwd)
        page.fill("input[name='confirmPassword']", new_pwd)
        print("检测到首次登录强制改密，已提交新密码")
        page.locator("button[type='submit'], input[type='submit']").first.click()
        page.wait_for_timeout(4000)


def open_overview(page):
    """新 UI 是 /project/overview，旧 UI 是 /dashboard，逐个试，直到页面上出现与门禁/覆盖率相关的区块。"""
    for path in ("/project/overview?id=%s" % KEY, "/dashboard?id=%s" % KEY):
        try:
            page.goto(BASE + path, wait_until="domcontentloaded", timeout=60000)
            page.wait_for_load_state("networkidle", timeout=30000)
        except Exception as exc:  # noqa: BLE001
            print("页面加载等待超时:", exc)
        if page.locator("text=Quality Gate").count() or page.locator("text=Coverage").count():
            return page.url
    return page.url


def main():
    values = None
    try:
        values = fetch_measures()
    except Exception as exc:  # noqa: BLE001
        print("拉取指标失败:", exc)
    if not values or values.get("coverage") is None:
        print("项目尚无覆盖率数据（扫描未完成或未导入 JaCoCo），不生成截图")
        return 1

    make_public()

    from playwright.sync_api import sync_playwright

    with sync_playwright() as pw:
        browser = pw.chromium.launch(args=["--no-sandbox"])
        # 先匿名访问（项目已设为 public 就不需要登录）；匿名被拦再走表单登录
        context = browser.new_context(viewport={"width": 1680, "height": 1050}, device_scale_factor=1)
        page = context.new_page()

        url = open_overview(page)
        need_login = page.locator("input[name='login']").count() or page.locator("input[name='oldPassword']").count()
        if need_login:
            print("页面要求登录，转表单登录")
            ui_login(page)
            url = open_overview(page)

        print("截图页面:", url)
        print("页面标题:", page.title())
        body = page.inner_text("body")[:600].replace("\n", " | ")
        print("页面文本片段:", body)
        os.makedirs(os.path.dirname(OUT_PNG), exist_ok=True)
        page.screenshot(path=OUT_PNG, full_page=False)
        print("截图已保存:", OUT_PNG, os.path.getsize(OUT_PNG), "字节")
        browser.close()

        if "Coverage" not in body:
            print("截图不是项目总览（页面里没有 Coverage），本次截图无效")
            return 1

    print("覆盖率:", (values or {}).get("coverage"), "质量门:", (values or {}).get("alert_status"))


if __name__ == "__main__":
    sys.exit(main())
