# Lab8 指标 ↔ 看板 ↔ 告警对照（后端 · 龙）

## 一、暴露端点与公共标签

- 指标端点：`/actuator/prometheus`
- Scrape 配置：`deploy/prometheus.yml`，job `campus-overflow`，target `backend:8080`，采集间隔 15s
- 告警规则文件：`deploy/prometheus-rules.yml`；看板 JSON：`deploy/grafana/dashboards/campus-overflow.json`（标题「CampusOverflow 运行监控」）
- 规则与面板里的筛选标签统一为 `job="campus-overflow"`
- 依赖：`micrometer-registry-prometheus`（co-bootstrap）

### 本地端点实测记录（2026-12-09）

- `GET http://localhost:8080/actuator/prometheus` 返回 HTTP 200。
- 4 个指标均已暴露，本地启动初值：

| 指标 | 实测初值 |
|---|---|
| `co_outbox_backlog` | 0.0 |
| `co_outbox_dead_letters` | 12.0（历史遗留死信，非本次新增） |
| `co_reputation_mismatches` | 0.0 |
| `http_server_requests_seconds` | Timer 已注册（`_count/_sum/_bucket` + `_max`），随请求产生样本 |

## 二、指标 ↔ 看板 panel ↔ 告警规则对照

| 指标名 | 类型 | 含义 / 来源 | 代码位置 | 看板 panel | 告警规则 |
|---|---|---|---|---|---|
| `co_outbox_backlog` | Gauge | 发件箱未投递积压数（`attempts < maxAttempts`） | `OutboxRelay.java:70` | 「发件箱积压」 | `OutboxBacklogHigh` |
| `co_outbox_dead_letters` | Gauge | 死信事件数（`attempts >= maxAttempts`） | `OutboxRelay.java:71` | 「发件箱死信」 | `OutboxDeadLetters` |
| `co_reputation_mismatches` | Gauge | 声誉对账不一致账户数（FF-8，应恒为 0） | `ReputationJobs.java:26` | 「声誉对账不一致账户（FF-8）」 | `ReputationReconcileMismatch` |
| `http_server_requests_seconds` | Timer | HTTP 请求耗时 / 次数，带 `status`、`uri`、`method` 标签 | Actuator 自动暴露 | 5xx 错误率、请求速率、延迟分位、状态码分布 | `HttpP95LatencyHigh`、`Http5xxRateHigh` |

### 告警规则原文（`deploy/prometheus-rules.yml`，group `campus-overflow-slo`，共 6 条）

| 规则名 | expr（仓库原文） | for / 级别 | 说明 |
|---|---|---|---|
| `HttpP95LatencyHigh` | `histogram_quantile(0.95, sum by (le) (rate(http_server_requests_seconds_bucket{job="campus-overflow"}[5m]))) > 0.5` | 5m / warning | SLO-1：接口 P95 > 500ms |
| `Http5xxRateHigh` | `sum(rate(http_server_requests_seconds_count{job="campus-overflow",status=~"5.."}[5m])) / clamp_min(sum(rate(http_server_requests_seconds_count{job="campus-overflow"}[5m])), 0.001) > 0.01` | 5m / critical | SLO-2：5xx 错误率 > 1%；分母 `clamp_min(..., 0.001)` 防除零 |
| `BackendDown` | `up{job="campus-overflow"} == 0` | 1m / critical | 容器挂了或 Actuator 不再暴露 |
| `OutboxBacklogHigh` | `co_outbox_backlog > 100` | 5m / warning | 事务性发件箱积压超 100 |
| `OutboxDeadLetters` | `co_outbox_dead_letters > 0` | 1m / critical | 出现死信即人工介入（#61 接入） |
| `ReputationReconcileMismatch` | `co_reputation_mismatches > 0` | 1m / critical | FF-8：声誉账户与流水对不上，非零即人工介入 |

### 看板面板清单（`campus-overflow.json`，共 10 个 panel）

| panel 标题 | 类型 | expr（仓库原文） |
|---|---|---|
| 服务状态（up） | stat | `up{job="campus-overflow"}` |
| 5xx 错误率（5m） | stat | `sum(rate(http_server_requests_seconds_count{job="campus-overflow",status=~"5.."}[5m])) / clamp_min(sum(rate(http_server_requests_seconds_count{job="campus-overflow"}[5m])), 0.001)` |
| 发件箱积压 | stat | `sum(co_outbox_backlog)` |
| 发件箱死信 | stat | `sum(co_outbox_dead_letters)` |
| 声誉对账不一致账户（FF-8） | stat | `sum(co_reputation_mismatches)` |
| JVM 堆使用 | stat | `sum(jvm_memory_used_bytes{job="campus-overflow",area="heap"}) / clamp_min(sum(jvm_memory_max_bytes{job="campus-overflow",area="heap"}), 1)` |
| 请求速率（按 URI，1m） | timeseries | `sum by (uri) (rate(http_server_requests_seconds_count{job="campus-overflow"}[1m]))` |
| 接口延迟 P50 / P95 / P99 | timeseries | `histogram_quantile(0.50/0.95/0.99, sum by (le) (rate(http_server_requests_seconds_bucket{job="campus-overflow"}[5m])))` |
| JVM 堆 / 非堆内存 | timeseries | `sum by (area) (jvm_memory_used_bytes{job="campus-overflow"})` |
| HTTP 状态码分布（1m） | timeseries | `sum by (status) (rate(http_server_requests_seconds_count{job="campus-overflow"}[1m]))` |

### 同链路备查指标（未接面板与告警）

- `co_outbox_published_total`（Counter，已投递事件数）
- `co_outbox_failed_total`（Counter，投递失败次数）

## 三、监控环境地址（本机演练容器栈）

- Prometheus：`http://localhost:9090`，无登录
- Grafana：`http://localhost:3000`，`admin / CampusOverflow2026`
- 说明：该栈为部署 / 本机环境；本地用 `localhost` 无法从其他机器访问，面板与规则以环境内实际配置为准。

## 四、5xx 告警演练（Http5xxRateHigh）

目标：构造一次可控 500，验证 `Http5xxRateHigh` 能进入 firing，演练完撤销并确认告警恢复（resolved）。

### 告警口径（仓库原文，已核对）

- 规则名：`Http5xxRateHigh`，severity `critical`，`for: 5m`
- 表达式：`sum(rate(http_server_requests_seconds_count{job="campus-overflow",status=~"5.."}[5m])) / clamp_min(sum(rate(http_server_requests_seconds_count{job="campus-overflow"}[5m])), 0.001) > 0.01`
- 触发条件：5xx 占比 > 1%，并持续满 5 分钟；分母 `clamp_min(..., 0.001)` 防除零
- 抓取：job `campus-overflow`，target `backend:8080`，`/actuator/prometheus`，采集间隔 15s

### 执行分工

- 监控栈与后端都在部署同学（何）本机容器栈内，龙本机连不进其 localhost；演练由何在本机执行故障注入，龙提供注入口径与截图要求，截图回传后回填本节与 D2 报告。
- 进程版后端不在容器抓取网络内，不能作为演练对象；必须在 `observability` 容器栈里的 backend 上注入。

### 注入与触发步骤

1. 起齐 observability 栈：`docker compose -f deploy/docker-compose.yml --profile observability up -d --build`；确认 Prometheus Targets 中 `campus-overflow` 为 up，`/actuator/prometheus` 能取到 `http_server_requests_seconds_count`。
2. 可控 500 注入（推荐方式，演练后必须删除，不进 v1.0-final）：临时加一个 GET 测试端点，方法内直接 `throw new RuntimeException("chaos-500")`；`GlobalExceptionHandler.unexpected` 会兜底返回 HTTP 500（`SYS-500`），并计入 `status="5.."`。
3. 用 curl / 压测工具循环打该临时端点，持续 ≥ 6 分钟（覆盖 `for: 5m` + 15s 采集余量），使 5xx 占比越过 1%。
4. 在 Prometheus Alerts（`http://localhost:9090/alerts`）或 Grafana「5xx 错误率（5m）」面板观察 `Http5xxRateHigh` 进入 **Firing**，截第一张图。
5. 停掉注入、删除临时端点；等 5xx 占比回落并过 `for` 窗口，告警自动转为 **Resolved / Inactive**，截第二张图。

### 两张截图要求

- **firing 图**：能看清告警名 `Http5xxRateHigh`、severity `critical`、状态 Firing、当前 5xx 占比与时间；Prometheus Alerts 页或 Grafana 告警 / 5xx 面板均可。
- **resolved 图**：同一位置，状态变为 Resolved / Inactive，时间晚于 firing 图。
- 两张图带浏览器地址栏或页面时间，可辨认为 campus-overflow 栈；另记录触发时间、调用次数、5xx 占比。

演练结果（2026-12-10 由何在部署环境执行完成）：

- 触发方式：在 observability 容器栈 backend 上注入可控 500，使 5xx 占比越过 1% 阈值并持续满 `for: 5m`。
- firing 记录：`Http5xxRateHigh` 状态 **FIRING**，severity `critical`，Active Since `2026-12-10T01:27:37Z`，当前 5xx 占比 `0.8671`（约 86.7%）；截图 `lab8-5xx-firing.png`。
- resolved 记录：停止注入并撤销临时端点后，截图中列出的规则全部回到 **Inactive**，`Http5xxRateHigh` 为 0 active，Firing 计数 0；截图 `lab8-5xx-resolved.png`。（注：本次演练栈加载的规则为当时版本；main 现状规则共 6 条，见第二节。）
- 调用次数：截图未回传具体调用次数，以 Prometheus / Grafana 运行记录为准。

## 五、待核对缺口与阻塞点

- **`co_outbox_published_total`、`co_outbox_failed_total`**：仍只在 `/actuator/prometheus` 暴露，未接面板与告警，记入后续迭代。
- **`co_outbox_dead_letters`**：已于 2026-12-10（#61）接入看板面板「发件箱死信」与告警 `OutboxDeadLetters`，原缺口已闭环。
- 500 firing / resolved 演练：**已完成**（2026-12-10，何在部署环境 observability 栈注入可控 500），firing / resolved 两张截图归档于本节同目录 `lab8-5xx-firing.png`、`lab8-5xx-resolved.png`。环境在其本机 localhost，龙未直接操作注入。
- 异常→500 链路已由 `GlobalExceptionHandler.unexpected` 确认：未捕获异常统一返回 HTTP 500（`SYS-500`），会被 `http_server_requests_seconds{status="5xx"}` 记录。
