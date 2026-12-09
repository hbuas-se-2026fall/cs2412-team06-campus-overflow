# deploy-evidence 部署证据（何 · 基础设施/部署脚本）

> 对应 Lab8 分工：服务器初始化 → 拉镜像起整套 → 六件套 healthy → 每日备份与真实恢复。
> 本目录证据分两类：**本机容器演练证据**（已留档）与**待课程服务器下发后补充**的线上证据。

## 一、证据清单

| 文件 | 对应分工要求 | 状态 |
| --- | --- | --- |
| `compose-ps.txt` | 六件套 `compose ps` 输出 | 本机演练，已留档 |
| `health-checks.txt` | 六件套健康检查输出 | 本机演练，已留档 |
| `备份恢复日志.md` | 备份命令 + 真实恢复一次的日志 | 本机演练，已留档 |
| `campus_overflow_2026-12-09.sql` | 备份导出文件（恢复演练附件） | 本机演练，已留档 |
| `../../deploy/backup/` | 备份脚本 + 每日 3:00 cron 配置（部署资产） | 已入库，服务器安装即可 |

## 二、本机演练口径（2026-12-09）

- 六件套容器：`co-mysql` / `co-redis` / `co-backend` / `co-web` / `co-prometheus` / `co-grafana`，全部 healthy；
- 监控：Prometheus 采集 `backend:8080/actuator/prometheus`（target UP），5 条告警规则已加载；Grafana 数据源与看板自动装配；
- 备份/恢复：`mysqldump` 导出 20 张表结构，导回退出码 0，表数一致，校验 `restore-ok`；
- 镜像为本机由宿主已编译产物构建（正式镜像由 CI `images` job 构建推送 GHCR）；容器栈库内无业务数据。

## 三、待课程服务器下发后补充

1. 服务器 `/opt/campus-overflow` 克隆、按 `.env.example` 写 `.env`、生成 `CO_FIELD_KEY` 的初始化记录；
2. 线上 `compose ps` 与健康检查截图；
3. 服务器上安装 `deploy/backup/` 的 cron（每日 3:00），补最近一次备份日志；
4. 真实流量下的 Grafana 看板截图、线上系统 URL。

## 四、复现命令

正式/服务器环境（仓库 compose）：
```bash
docker compose -f deploy/docker-compose.yml --profile observability up -d
```

> 本机演练曾用一份本地覆盖层调整健康检查（WSL2 下容器内 loopback 连通性 workaround），该覆盖层不入库，不影响正式编排与 CI。

