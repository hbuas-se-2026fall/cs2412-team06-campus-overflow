# Lab8 提交物归档（CI/CD、容器化与上线）

> 对应课程 Lab 8（第 15 周）。五份提交物逐条对应实体文件或线上地址，来源可追溯到具体 PR 与 CI run。

## 一、提交物对照

| # | 课程要求 | 本仓库对应 | 状态 |
| --- | --- | --- | --- |
| 1 | 可访问的线上系统 URL | `http://10.91.86.74:8080`（局域网主机形态） | **可用**：PO 本机 WSL2 + Docker 起整套六容器，组员同网段访问返回 200；课程测试服务器子域名尚未下发，拿到后按第五节切换 |
| 2 | CI/CD 流水线成功记录截图 | `docs/lab8/ci-run-149.png`、`ci-run-149-graph.png`、`ci-run-149.md` | 已入库：main `0349946` 的 run #149 六任务记录（五个 success + `部署到测试环境` skipped），逐个 job 的结论与耗时见 `ci-run-149.md`；`deploy` 待 `DEPLOY_HOST` 等 vars 配好即生效 |
| 3 | Grafana Dashboard 截图（含真实流量） | `docs/lab8/grafana-dashboard.png` + `prometheus-checks.json` + `compose-ps.txt` | 已入库：PR #61 合并后 main run #132 的 `compose-smoke` 起整套环境、打 40 轮真实请求后由 Playwright 抓取；`prometheus-checks.json` 记 `up=1`、`p95=0.0152s`、`requests_total=148` |
| 4 | 《运维手册 v1.0》 | `docs/lab8/运维手册v1.0.md` | 完成 |
| 5 | docker-compose.yml / Dockerfile / CI 配置入库 | `deploy/`、`.github/workflows/ci.yml` | 完成 |

## 二、容器化设计

- **后端 `deploy/backend.Dockerfile`**：三阶段。`maven:3.9-eclipse-temurin-21` 编译 → `eclipse-temurin:21-jdk-alpine` 用 `jlink` 裁出只含 14 个模块的定制 JRE → `alpine:3.20` 运行时。镜像里没有 JDK、没有源码、没有 Maven；容器以非 root 用户 `app` 运行；`-XX:MaxRAMPercentage=70 -XX:+ExitOnOutOfMemoryError`。
- **前端 `deploy/frontend.Dockerfile`**：`node:20-alpine` + `npm ci` 构建 → `nginx:1.27-alpine` 运行时；`deploy/nginx.conf` 承担 SPA fallback、`/api` 反代、`/healthz` 健康检查、`/actuator/prometheus` 不对外。
- **编排 `deploy/docker-compose.yml`**：mysql / redis / backend / web / prometheus / grafana 六件套；全部带 healthcheck，`depends_on` 用 `condition: service_healthy` 保证启动顺序；监控组件在 `observability` profile；环境变量统一走 `deploy/.env`（模板 `deploy/.env.example`，`.env` 不入库）。
- **本地构建**：`deploy/docker-compose.build.yml` 覆盖层，只在本地加 `build:`，生产用 GHCR 镜像。

## 三、监控设计

- `deploy/prometheus.yml`：15s 采集 `backend:8080/actuator/prometheus`，同时采集 Prometheus 自身。
- `deploy/prometheus-rules.yml` 6 条告警：P95 > 500ms（5 分钟）、5xx 占比 > 1%（5 分钟）、后端不可达、发件箱积压 > 100、发件箱死信 > 0、声誉对账不一致。
- `deploy/grafana/` 自动装配：数据源 `Prometheus`（uid `prometheus`）+ 看板 `CampusOverflow 运行监控`（uid `campus-overflow-slo`），10 个面板覆盖 6 个核心指标：服务 up、5xx 错误率、HTTP QPS 与状态码分布、P50/P95/P99 延迟、JVM 堆、发件箱积压与死信、对账不一致。
- **5xx 告警实测证据**：`lab8-5xx-firing.png`（`Http5xxRateHigh` FIRING，critical，Active Since 2026-12-10T01:27:37Z，5xx 占比 0.8671）与 `lab8-5xx-resolved.png`（注入撤销后全部 Inactive、Firing 0）；演练口径、步骤与指标对照见 `metrics-mapping.md`（PR #74）。

## 四、CI/CD 流水线

`backend`（checkstyle → 编译 → 单测 → ArchUnit → 覆盖率门禁 → 集成测试）→ `frontend`（ESLint → 类型检查 → 构建）→ `sonar`（基线 + 增量扫描，门禁阻塞）→ `images`（构建并推送 GHCR，main 打 `latest`）→ `deploy`（SSH `git reset --hard` + `compose pull/up` + Smoke Test `/actuator/health`）→ `compose-smoke`（无服务器时的部署演练：起整套 compose、验 Nginx 反代与 SPA fallback、打流量、校验 Prometheus 采集与告警规则、抓 Grafana 截图）。

`deploy` 在未配置 `DEPLOY_HOST` 变量时自动跳过，不会把流水线弄红；配好 `DEPLOY_HOST` / `DEPLOY_URL` 变量与 `DEPLOY_USER` / `DEPLOY_KEY` / `GHCR_TOKEN` 密钥后自动生效。

## 五、上线待办（需要课程侧信息）

> 当前以「局域网主机」形态交付并已验证可用；以下为拿到课程测试服务器后的切换清单。

1. 课程测试服务器子域名 + SSH 账号密钥 → 配到仓库 Variables/Secrets；
2. 服务器上 `/opt/campus-overflow` 克隆仓库、生成 `deploy/.env`（`openssl rand -base64 32` 生成 `CO_FIELD_KEY`）；
3. 首次部署后把 URL 发群里做「友测」，再截一张 Grafana 真实流量看板与 CI 成功记录；
4. 若服务器由他人维护，把《运维手册》第一节拓扑与第七节值班清单一起交给对方。
