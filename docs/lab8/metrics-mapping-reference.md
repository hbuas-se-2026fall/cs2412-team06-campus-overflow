# 监控指标 · 看板面板 · 告警规则 对照表（参考）

> 用途：指标映射文档（指标名 ↔ 看板 panel ↔ 告警 expr）的填写素材。
> 数据来源：仓库 `deploy/`（Prometheus 规则、Grafana 看板）与后端代码（Micrometer 注册）。
> job 标签统一为 `campus-overflow`。

## 一、后端自定义指标注册表

| 指标名 | 类型 | 注册位置 | 含义 |
| --- | --- | --- | --- |
| `co_outbox_backlog` | Gauge | `OutboxRelay`（co-bootstrap/outbox） | 未达最大重试次数、待投递的发件箱事件数 |
| `co_outbox_dead_letters` | Gauge | `OutboxRelay`（co-bootstrap/outbox） | 超过最大重试次数的死信事件数 |
| `co_outbox_published_total` | Counter | `OutboxRelay`（co-bootstrap/outbox） | 已成功发布的事件累计总数 |
| `co_outbox_failed_total` | Counter | `OutboxRelay`（co-bootstrap/outbox） | 发布失败的事件累计总数 |
| `co_reputation_mismatches` | Gauge（AtomicInteger） | `ReputationJobs`（co-reputation-infrastructure/jobs） | 声誉对账不一致的账户数 |

## 二、Grafana 看板面板 ↔ 指标 ↔ 查询表达式

看板：`CampusOverflow 运行监控`（uid `campus-overflow-slo`），共 10 个面板（「发件箱死信」为 2026-12-10 #61 新增）。

| 看板 panel 名 | 查询指标 | Prometheus expr |
| --- | --- | --- |
| 服务状态（up） | `up` | `up{job="campus-overflow"}` |
| 5xx 错误率（5m） | `http_server_requests_seconds_count` | `sum(rate(http_server_requests_seconds_count{job="campus-overflow",status=~"5.."}[5m])) / clamp_min(sum(rate(http_server_requests_seconds_count{job="campus-overflow"}[5m])), 0.001)` |
| 发件箱积压 | `co_outbox_backlog` | `sum(co_outbox_backlog)` |
| 发件箱死信 | `co_outbox_dead_letters` | `sum(co_outbox_dead_letters)` |
| 声誉对账不一致账户（FF-8） | `co_reputation_mismatches` | `sum(co_reputation_mismatches)` |
| JVM 堆使用 | `jvm_memory_used_bytes` / `jvm_memory_max_bytes` | `sum(jvm_memory_used_bytes{job="campus-overflow",area="heap"}) / clamp_min(sum(jvm_memory_max_bytes{job="campus-overflow",area="heap"}), 1)` |
| 请求速率（按 URI，1m） | `http_server_requests_seconds_count` | `sum by (uri) (rate(http_server_requests_seconds_count{job="campus-overflow"}[1m]))` |
| 接口延迟 P50 / P95 / P99 | `http_server_requests_seconds_bucket` | P50：`histogram_quantile(0.50, sum by (le) (rate(http_server_requests_seconds_bucket{job="campus-overflow"}[5m])))`；P95：`0.95`；P99：`0.99` |
| JVM 堆 / 非堆内存 | `jvm_memory_used_bytes` | `sum by (area) (jvm_memory_used_bytes{job="campus-overflow"})` |
| HTTP 状态码分布（1m） | `http_server_requests_seconds_count` | `sum by (status) (rate(http_server_requests_seconds_count{job="campus-overflow"}[1m]))` |

## 三、告警规则 ↔ 指标 ↔ 表达式

规则文件：`deploy/prometheus-rules.yml`，共 6 条。

| 告警名 | 触发指标 | expr | for | 级别 |
| --- | --- | --- | --- | --- |
| `HttpP95LatencyHigh` | `http_server_requests_seconds_bucket` | `histogram_quantile(0.95, sum by (le) (rate(http_server_requests_seconds_bucket{job="campus-overflow"}[5m]))) > 0.5` | 5m | warning |
| `Http5xxRateHigh` | `http_server_requests_seconds_count` | `sum(rate(http_server_requests_seconds_count{job="campus-overflow",status=~"5.."}[5m])) / clamp_min(sum(rate(http_server_requests_seconds_count{job="campus-overflow"}[5m])), 0.001) > 0.01` | 5m | critical |
| `BackendDown` | `up` | `up{job="campus-overflow"} == 0` | 1m | critical |
| `OutboxBacklogHigh` | `co_outbox_backlog` | `co_outbox_backlog > 100` | 5m | warning |
| `OutboxDeadLetters` | `co_outbox_dead_letters` | `co_outbox_dead_letters > 0` | 1m | critical |
| `ReputationReconcileMismatch` | `co_reputation_mismatches` | `co_reputation_mismatches > 0` | 1m | critical |

## 四、标准 Micrometer / Actuator 指标（自动暴露，无需自行注册）

| 指标 | 类型 | 说明 |
| --- | --- | --- |
| `http_server_requests_seconds` | Timer | 接口耗时；配套 `_seconds_count`（请求数）、`_seconds_bucket`（直方图桶）、`_seconds_sum`（累计耗时） |
| `jvm_memory_used_bytes` | Gauge | JVM 已用内存，标签 `area`（heap/nonheap） |
| `jvm_memory_max_bytes` | Gauge | JVM 最大可用内存 |

## 五、备注

- `co_outbox_dead_letters` 已于 2026-12-10（#61）接入看板面板「发件箱死信」与告警 `OutboxDeadLetters`（> 0 持 1m，critical）。
- `co_outbox_published_total`、`co_outbox_failed_total` 仍只在 `/actuator/prometheus` 暴露，未接面板与告警，记入后续迭代。
- 告警阈值：P95 > 500ms、5xx 占比 > 1%、发件箱积压 > 100、发件箱死信 > 0、声誉对账不一致数 > 0。
