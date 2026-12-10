"""Lab8：CI 内抓取 Grafana 看板截图（真实流量数据）+ 归档 Prometheus 校验结果。

用法（CI 内）：
    GRAFANA_USER=admin GRAFANA_PASSWORD=... python3 scripts/ci/capture_grafana_dashboard.py

前置：compose 已起 prometheus + grafana，且已向 backend 打过一轮真实请求，
      使 http_server_requests_seconds_* 有非零样本。
"""

import json
import os
import sys
import time
import urllib.parse
import urllib.request

BASE = "http://localhost:3000"
OUT_DIR = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "..", "docs", "lab8")
OUT_PNG = os.path.join(OUT_DIR, "grafana-dashboard.png")
OUT_JSON = os.path.join(OUT_DIR, "prometheus-checks.json")
DASHBOARD = "/d/campus-overflow-slo/campusoverflow?from=now-15m&to=now&refresh=10s&kiosk"
USER = os.environ.get("GRAFANA_USER", "admin")
PWD = os.environ.get("GRAFANA_PASSWORD", "admin")


def log(msg):
    print(f"[grafana-capture] {msg}", flush=True)


def fetch_prometheus():
    """把 Prometheus 侧的采集结果落成 JSON，作为看板数字的机器可读底稿。"""
    checks = {}
    queries = {
        "up": 'up{job="campus-overflow"}',
        "qps": "sum(rate(http_server_requests_seconds_count{job=\"campus-overflow\"}[5m]))",
        "p95": "histogram_quantile(0.95, sum by (le) (rate(http_server_requests_seconds_bucket{job=\"campus-overflow\"}[5m])))",
        "requests_total": 'sum(http_server_requests_seconds_count{job="campus-overflow"})',
    }
    for name, expr in queries.items():
        url = "http://localhost:9090/api/v1/query?" + urllib.parse.urlencode({"query": expr})
        try:
            raw = json.loads(urllib.request.urlopen(url, timeout=15).read())
            result = raw.get("data", {}).get("result", [])
            checks[name] = result[0]["value"][1] if result else None
        except Exception as exc:  # noqa: BLE001
            log(f"Prometheus 查询失败 {name}: {exc!r}")
            checks[name] = None
    return checks


def login_cookies():
    """走 Grafana 登录接口拿会话 Cookie，再注入浏览器。

    直接操作登录页表单会受前端水合与重定向影响（run #124 卡在 /login），
    接口方式是稳定契约：POST /login 返回 grafana_session Cookie。
    """
    req = urllib.request.Request(
        BASE + "/login",
        data=json.dumps({"user": USER, "password": PWD}).encode(),
        headers={"Content-Type": "application/json"},
    )
    resp = urllib.request.urlopen(req, timeout=15)
    raw = resp.headers.get_all("Set-Cookie") or []
    cookies = []
    for item in raw:
        pair = item.split(";", 1)[0]
        if "=" not in pair:
            continue
        name, value = pair.split("=", 1)
        cookies.append({"name": name.strip(), "value": value.strip(),
                        "domain": "localhost", "path": "/"})
    if not any(c["name"] == "grafana_session" for c in cookies):
        raise RuntimeError("登录接口未返回 grafana_session，凭据可能不对")
    log(f"登录成功，拿到 {len(cookies)} 个 Cookie")
    return cookies


def wait_grafana(timeout=180):
    deadline = time.time() + timeout
    while time.time() < deadline:
        try:
            body = json.loads(urllib.request.urlopen(BASE + "/api/health", timeout=5).read())
            if body.get("database") == "ok":
                log("Grafana 就绪")
                return True
        except Exception:  # noqa: BLE001
            time.sleep(5)
    return False


def main():
    os.makedirs(OUT_DIR, exist_ok=True)
    checks = fetch_prometheus()
    with open(OUT_JSON, "w", encoding="utf-8") as fh:
        json.dump(checks, fh, ensure_ascii=False, indent=2)
    log(f"Prometheus 指标: {checks}")

    if not wait_grafana():
        log("Grafana 在超时内未就绪")
        return 1

    from playwright.sync_api import sync_playwright

    cookies = login_cookies()

    with sync_playwright() as pw:
        browser = pw.chromium.launch(args=["--no-sandbox"])
        ctx = browser.new_context(viewport={"width": 1680, "height": 1050},
                                  device_scale_factor=1)
        ctx.add_cookies(cookies)
        page = ctx.new_page()

        page.goto(BASE + DASHBOARD, wait_until="domcontentloaded")
        # 等面板加载出数（Prometheus 15s 一次采集，给足时间）
        page.wait_for_timeout(12000)
        body = page.inner_text("body")
        has_panel = "CampusOverflow" in body or "请求速率" in body
        log(f"最终 url={page.url} 面板标题存在={has_panel}")
        page.screenshot(path=OUT_PNG, full_page=False)
        browser.close()

    if not has_panel:
        log("截图不是看板页（可能仍在登录或空白），本次无效")
        return 1
    log(f"截图已保存: {OUT_PNG}")
    return 0


if __name__ == "__main__":
    import urllib.parse  # noqa: E402  (仅用于 query 编码)

    try:
        code = main()
    except Exception:  # noqa: BLE001
        import traceback
        log(traceback.format_exc())
        code = 1
    sys.exit(code)
