# Lab8 部署 QA 验收清单（SM + QA · 王）

> 对应实验 Lab8（CI/CD、容器化部署与上线）。用于在本机演练环境与后续测试服务器上，逐条核对容器编排、健康检查、反向代理、监控采集、告警规则、备份恢复与流水线是否满足验收门槛。
> 负责人：王（SM + QA，xh314159261）｜ 基线 main `50b8955` ｜ 评审依据：`docs/team/review-checklist.md` v1.0、`docs/lab8/README.md`、`docs/lab8/运维手册v1.0.md`
> 证据口径：本机演练证据见 `docs/lab8/deploy-evidence/`（#56 留档）；标注「待线上」的项需课程测试服务器下发后补核。

## 一、验收环境与状态口径

| 环境 | 说明 | 证据 |
| --- | --- | --- |
| 本机 / CI 演练 | Docker Compose 起整套六件套，跑健康检查、反代、SPA fallback、采集与告警规则校验、备份恢复演练 | `deploy-evidence/compose-ps.txt`、`health-checks.txt`、`备份恢复日志.md`；CI `compose-smoke` job |
| 测试服务器（待下发） | 课程测试服务器子域名 + SSH 凭据到位后，部署正式镜像、安装 cron、补真实流量看板与线上 URL | 待补：线上 `compose ps`、健康检查、Grafana 真实流量截图、最近一次线上备份日志 |

状态标记：✅ 本机/CI 已核通过 ｜ ⚠️ 配置就位、待线上验证 ｜ 🚧 环境阻塞（依赖他人/外部环境访问，非漏做）｜ ❌ 未通过（无）

## 二、验收清单

### 1. 编排与一键启动

| 编号 | 验收项 | 检查点 / 命令 | 预期结果 | 状态 | 证据 |
| --- | --- | --- | --- | --- | --- |
| D-01 | 评委四步一键启动 | 干净环境 `git clone` → `cd` → `docker compose up -d`（根 `compose.yaml`，本地构建，免 `.env`、免登录镜像仓库） | 六件套依次拉起，无缺文件、无强制注入缺失变量 | ✅ | README「0. 一键启动」；CI `compose-smoke` 按四步执行 `docker compose up -d --build` |
| D-02 | 六个容器全部 healthy | `docker compose ps` | `co-mysql` / `co-redis` / `co-backend` / `co-web` / `co-prometheus` / `co-grafana` 均 `healthy` | ✅ | `deploy-evidence/compose-ps.txt` |
| D-03 | 启动顺序受健康检查约束 | `depends_on` 均为 `condition: service_healthy`：backend 等 mysql/redis，web 等 backend，grafana 等 prometheus | 依赖未就绪不启动下游，无竞态 | ✅ | `deploy/docker-compose.yml`、根 `compose.yaml` |
| D-04 | 监控组件 profile 隔离 | 服务器编排 `deploy/docker-compose.yml` 中 prometheus/grafana 挂 `observability` profile；不带 profile 只起应用四件套 | 应用与监控可分启停 | ✅ | `deploy/docker-compose.yml` |

### 2. 后端健康与服务可达

| 编号 | 验收项 | 检查点 / 命令 | 预期结果 | 状态 | 证据 |
| --- | --- | --- | --- | --- | --- |
| D-05 | 后端存活/就绪探针 | `curl http://localhost:8080/actuator/health/readiness` | 返回 `{"status":"UP"}`，含 liveness/readiness 分组 | ✅ | `deploy-evidence/health-checks.txt`：backend `UP` |
| D-06 | MySQL 可读 | `docker exec co-mysql mysqladmin ping` | `mysqld is alive` | ✅ | `health-checks.txt` [mysql] |
| D-07 | Redis 可达 | `docker exec co-redis redis-cli ping` | `PONG` | ✅ | `health-checks.txt` [redis] |
| D-08 | 后端容器非 root 运行 | 运行时镜像 `USER app`，无 JDK / 源码 / Maven | 进程以非 root 用户 `app` 运行 | ✅ | `deploy/backend.Dockerfile` 阶段 3 |

### 3. 前端与反向代理（Nginx）

| 编号 | 验收项 | 检查点 / 命令 | 预期结果 | 状态 | 证据 |
| --- | --- | --- | --- | --- | --- |
| D-09 | Web 健康检查 | `curl http://localhost/healthz` | `ok`（Nginx 本地返回，不经过后端） | ✅ | `deploy/nginx.conf` `location = /healthz`；CI 已校验 |
| D-10 | 首页可达 | `curl -o /dev/null -w '%{http_code}' http://localhost/` | 200 | ✅ | CI `compose-smoke`「验证 Nginx 反代与 SPA fallback」 |
| D-11 | SPA 深链回退 | `curl http://localhost/some/spa/route` | 回退 `index.html`，200（前端路由接管） | ✅ | `nginx.conf` `try_files $uri $uri/ /index.html`；CI 已校验 |
| D-12 | `/api` 同源反代 | `curl http://localhost/api/v1/questions?size=5`、`/api/v1/tags/popular` | 均 200；Cookie（SESSION / XSRF-TOKEN）无需跨域 | ✅ | `nginx.conf` `location /api/`；CI 断言两个接口 200 |
| D-13 | Actuator 不对外开放 | 仅 `/actuator/health` 经 Nginx 暴露；其余 actuator 端点（prometheus/env/beans 等）无 `location` | 外部不能直达管理端点 | ✅ | `nginx.conf` 只放行 health；`/actuator/prometheus` 不对外 |

### 4. 安全配置

| 编号 | 验收项 | 检查点 | 预期结果 | 状态 | 证据 |
| --- | --- | --- | --- | --- | --- |
| D-14 | 敏感配置不入库 | `.env` 在 `.gitignore`；仓库无真实口令 / Token | 入库的仅 `.env.example` 占位值 | ✅ | `.gitignore`（`.env`、`deploy/.env`）；`deploy/.env.example` |
| D-15 | 生产密钥强制注入 | 服务器编排 backend 的 `CO_FIELD_KEY` 用 `:?` 强制注入，无默认生产值 | 缺密钥则拒绝启动，不退回弱默认 | ✅ | `deploy/docker-compose.yml` |
| D-16 | Grafana 访问控制 | 禁匿名登录、禁自助注册；默认账号走环境变量 | 看板不对外开放匿名访问 | ✅ | `deploy/docker-compose.yml` grafana 环境变量 |
| D-17 | 安全响应头 | 静态资源补 `X-Content-Type-Options` / `X-Frame-Options` / `Referrer-Policy` | 响应头齐备 | ✅ | `nginx.conf` |
| D-18 | 本地演示密钥隔离 | 根 `compose.yaml` 为干净环境启动兜底的 `CO_FIELD_KEY` 默认值仅用于本地 dev；生产由 `deploy/.env` 覆盖 | 不把演示默认值带入正式环境 | ⚠️ | 根 `compose.yaml` `SPRING_PROFILES:-dev`；需在上线前确认 prod 覆盖 |

### 5. 监控采集与看板

| 编号 | 验收项 | 检查点 | 预期结果 | 状态 | 证据 |
| --- | --- | --- | --- | --- | --- |
| D-19 | Prometheus 采到后端 | 查询 `up{job="campus-overflow"}` | backend target = UP，self = UP | ✅ | `health-checks.txt`：target UP；CI 断言 `up == 1` |
| D-20 | 告警规则全部加载 | `curl /api/v1/rules` 统计规则数 | 5 条规则全部加载（≥3 的下限断言已在 CI 生效） | ✅ | `deploy/prometheus-rules.yml`；`metrics-mapping-reference.md` 第三节 |
| D-21 | Grafana 看板自动装配 | 数据源 Prometheus + 看板 `campus-overflow-slo` 9 面板 provisioning | 起容器即出看板，无需手工导入 | ✅ | `deploy/grafana/provisioning/`、`campus-overflow.json` |
| D-22 | 指标 ↔ 面板 ↔ 告警可追溯 | 自定义指标 5 个、9 面板、5 告警有对照表 | 指标名/expr/注册位置一致 | ✅ | `docs/lab8/metrics-mapping-reference.md` |

### 6. 告警规则核对（5 条）

| 告警名 | 指标 | 表达式要点 | for | 级别 | 核对 |
| --- | --- | --- | --- | --- | --- |
| `HttpP95LatencyHigh` | `http_server_requests_seconds_bucket` | P95 > 0.5s | 5m | warning | ✅ 阈值与 SLO 一致 |
| `Http5xxRateHigh` | `http_server_requests_seconds_count` | 5xx 占比 > 1% | 5m | critical | ✅ 规则/阈值已核对（实战演练见 D-35） |
| `BackendDown` | `up` | `up == 0` | 1m | critical | ✅ |
| `OutboxBacklogHigh` | `co_outbox_backlog` | 积压 > 100 | 5m | warning | ✅ |
| `ReputationReconcileMismatch` | `co_reputation_mismatches` | 不一致数 > 0 | 1m | critical | ✅ |

> 遗留观察：`co_outbox_dead_letters` / `co_outbox_published_total` / `co_outbox_failed_total` 已注册暴露，但当前看板与告警尚未接入（见对照表第五节备注），记入后续迭代；该面板/告警缺口归属待向 PO 确认。

> **5xx 告警实战演练（D-35）状态**：`Http5xxRateHigh` 的规则配置与阈值已核对通过，但 firing / resolved 实战演练尚未完成，标 🚧 环境阻塞——本机无 Docker、起不了监控栈，也连不到何（bozhi0709）起齐 Prometheus(9090) / Grafana(3000) 的部署环境。待何提供可访问的后端 / Prometheus / Grafana 地址与账号后，构造一次可控 500，截取 firing 与 resolved 两张图回填 D-35；若环境在何本机，可由何配合跑一次故障注入，QA 记录结果。

### 7. 数据库备份与恢复

| 编号 | 验收项 | 检查点 | 预期结果 | 状态 | 证据 |
| --- | --- | --- | --- | --- | --- |
| D-23 | 备份脚本可读配置 | `deploy/backup/backup.sh` 从 `deploy/.env` 读 `DB_PASSWORD`，不写死凭据 | 无硬编码口令 | ✅ | `deploy/backup/backup.sh` |
| D-24 | 导出一致性 | `mysqldump --single-transaction --routines --triggers --no-tablespaces`，gzip 压缩 | InnoDB 一致性快照，过程不锁表 | ✅ | `backup.sh`；`备份恢复日志.md` |
| D-25 | 恢复演练通过 | 导回退出码 0，表数与备份前一致（20 张表），校验 `restore-ok` | 备份可恢复 | ✅ | `备份恢复日志.md`、`campus_overflow_2026-12-09.sql` |
| D-26 | 保留策略 | 清理 14 天前备份（`BACKUP_RETENTION_DAYS` 可配） | 过期备份自动删除 | ✅ | `backup.sh` |
| D-27 | 定时任务 | `crontab.txt` 每日 03:00 执行备份，日志落 `/opt/backup/backup-cron.log` | 服务器安装后定时跑 | ⚠️ | 脚本/cron 已入库；线上 cron 安装与首次线上备份日志待服务器下发 |
| D-28 | Redis 不纳入备份 | Redis 仅存会话与排行榜（AOF 持久化），不做 SQL 备份 | 备份范围说明清楚 | ✅ | `deploy/backup/README.md` |

### 8. CI/CD 流水线

| 编号 | 验收项 | 检查点 | 预期结果 | 状态 | 证据 |
| --- | --- | --- | --- | --- | --- |
| D-29 | 后端门禁链 | Checkstyle → 编译 → 单测 → ArchUnit → 覆盖率门禁 → 集成测试 | main 上后端 job 绿 | ✅ | `.github/workflows/ci.yml` `backend` |
| D-30 | 前端门禁链 | ESLint → 类型检查 → 构建 | main 上前端 job 绿 | ✅ | `frontend` job |
| D-31 | Sonar 扫描 | 基线 + 增量两次分析，质量门阻塞 | 扫描 job 绿，门禁结论可追溯 | ✅ | `sonar` job；`docs/lab7/` 产物 |
| D-32 | 镜像构建推送 GHCR | `images` job 构建 backend/web 镜像，main 打 `latest` + sha；buildx 关 provenance/sbom | 镜像可拉取，回滚按 sha | ⚠️ | `images` job（push 触发；PR 阶段 skipped 属设计） |
| D-33 | 部署 job 就绪待配 | `deploy` job：SSH `reset --hard` + compose pull/up + Smoke Test；未配 `DEPLOY_HOST` 自动跳过 | 配齐 vars/secrets 即自动生效，不配不红 | ⚠️ | `deploy` job；待 `DEPLOY_HOST/DEPLOY_USER/DEPLOY_KEY/GHCR_TOKEN` |
| D-34 | 无服务器部署演练 | `compose-smoke` 起整套、打真实流量、校验采集与规则、抓 Grafana 截图归档 | 无服务器也能证明编排与监控可用 | ✅ | `compose-smoke` job；artifact `lab8-monitoring` |
| D-35 | 5xx 告警实战演练 | 在 observability 环境构造可控 500，触发 `Http5xxRateHigh` 进入 firing；流量恢复后回到 resolved | 截到 firing、resolved 两张图，告警状态流转与预期一致 | 🚧 | 环境阻塞：待何提供 Prometheus(9090) / Grafana(3000) 访问地址与账号；本机起不了监控栈、连不到部署环境 |

## 三、待线上补充项（阻塞于课程测试环境）

1. 服务器 `/opt/campus-overflow` 克隆、按 `.env.example` 写 `.env`、生成 `CO_FIELD_KEY` 的初始化记录；
2. 线上 `compose ps` 与健康检查截图；
3. 安装 `deploy/backup/` cron，补最近一次线上备份日志；
4. 真实流量下的 Grafana 看板截图、线上系统 URL；
5. 配齐 `deploy` job 的 vars/secrets 后，复核 Smoke Test 通过记录；
6. 5xx 告警 `Http5xxRateHigh` 的 firing / resolved 实战演练截图（D-35）：待何提供 observability 环境访问地址后补跑，属环境阻塞、非漏做。

## 四、验收命令速查（服务器 / 本机通用）

```bash
# 起整套（含监控）
docker compose -f deploy/docker-compose.yml --profile observability up -d

# 容器状态
docker compose ps

# 健康检查
curl -fsS http://localhost/actuator/health
curl -fsS http://localhost/healthz

# 接口反代抽查
curl -fsS http://localhost/api/v1/questions?size=5
curl -fsS http://localhost/api/v1/tags/popular

# Prometheus 采集与规则
curl -fsS 'http://localhost:9090/api/v1/query?query=up%7Bjob%3D%22campus-overflow%22%7D'
curl -fsS 'http://localhost:9090/api/v1/rules'
```

> 本清单由 QA 王依据 main 仓库配置与 #56 本机演练证据核对填写；线上项待测试环境下发后逐条补核并回填状态。
