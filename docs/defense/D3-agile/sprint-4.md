# Sprint 4 记录 — CI/CD、容器化部署与上线

> 模板 C2。对应实验 Lab8（CI/CD、容器化部署与上线）。
> SM/记录：王（xh314159261）｜ 证据：`docs/lab8/`、`docs/retro/sprint-4.md`、`.github/workflows/ci.yml`

## 1. 基本信息

| 项 | 内容 |
| --- | --- |
| Sprint 编号 | Sprint 4 |
| 起止日期 | 第 14–15 周（仓库提交：2026-12-09 ~ 2026-12-10；精确起讫日期待回填） |
| Sprint 目标（一句话） | 完成 Docker 容器化、CI/CD 流水线、监控告警与部署证据归档，输出可一键启动的部署版本 |
| 计划 / 完成工作量 | 任务卡 5 项（L8-T1 ~ T5）仓库侧全部落地；线上证据项阻塞于课程测试服务器（故事点未估点） |

## 2. Sprint 计划会

| Issue/任务 | 用户故事 / 任务 | 负责人 | 关联 PR / 证据 |
| --- | --- | --- | --- |
| L8-T1 | 容器化与编排：后端三阶段镜像、前端多阶段镜像、compose 六件套 healthcheck 与 `service_healthy` 启动顺序 | PO 喻向鹏 | #54（`99aa537`）；`deploy/backend.Dockerfile`、`frontend.Dockerfile`、`deploy/docker-compose.yml`、根 `compose.yaml` |
| L8-T2 | 监控告警：Prometheus 15s 采集、5 条告警规则、Grafana 数据源 + 9 面板 provisioning | PO 喻向鹏 | #54；`deploy/prometheus.yml`、`prometheus-rules.yml`、`deploy/grafana/` |
| L8-T3 | CI/CD 流水线：`images` 推 GHCR、`deploy` SSH 部署 + Smoke Test、`compose-smoke` 无服务器演练；四步一键启动修复 | PO 喻向鹏 | #54、#55（`556abd1`）；`.github/workflows/ci.yml` |
| L8-T4 | 部署证据归档 + 数据库备份：`mysqldump` 脚本 + 每日 03:00 cron + 14 天保留；`compose ps`/健康检查/备份恢复证据；指标↔面板↔告警对照表 | 何 | #56（`50b8955`）；`deploy/backup/`、`docs/lab8/deploy-evidence/`、`metrics-mapping-reference.md` |
| L8-T5 | QA 部署验收清单：逐条核对编排/健康检查/反代/采集告警/备份恢复/流水线，区分本机已核与待线上项 | 王 | #57；`docs/lab8/deploy-acceptance-checklist.md` |

## 3. 燃尽图

见 `burndown/README.md`「Sprint 4」小节（任务卡剩余量计数；Insights 截图待补）。

## 4. Sprint 评审会与回顾会

**评审会**：容器化一次成型（后端非 root 最小运行时、前端 nginx 运行时）；监控装配自动化（起容器即出看板）；流水线分层清晰（后端/前端/Sonar/镜像/部署 Smoke/编排演练）；部署证据与备份留档；运维手册 v1.0、验收清单、指标对照表随代码入库。线上 URL、真实流量 Grafana 截图、线上 cron 备份日志阻塞于测试服务器下发。

**回顾会**（事实骨架已填，现场投票待回填）：
- 做得好：容器化一次成型；监控装配自动化；流水线分层清晰；部署证据与备份留档；文档跟随代码。
- 待改进：Lab8 PR 合并时人工评审缺位（事后由 QA 补）；线上证据受外部环境阻塞；本机无 Docker/JDK21；部分发件箱指标未接看板/告警；两套编排口径需对齐。
- 行动项：补 Lab8 三 PR 的 QA 事后评审（王，进行中）；服务器下发后补线上证据（PO+王，待环境）；未接入发件箱指标补看板/告警（龙/何，待排期）；对齐两套 compose 口径（王+从，待排期）。
- 完整纪要：`docs/retro/sprint-4.md`；匿名卡片：`docs/retro/sprint-4-sailboat.md`。

## 5. 出勤

| 成员 | 计划会 | 评审会 | 回顾会 | 站会次数 |
| --- | --- | --- | --- | --- |
| 喻向鹏（PO） | 待补 | 待补 | 待回填 | 待补 |
| 王（SM/QA） | 待补 | 待补 | 待回填 | 待补 |
| 龙（后端） | 待补 | 待补 | 待回填 | 待补 |
| 何（后端） | 待补 | 待补 | 待回填 | 待补 |
| 从（前端） | 待补 | 待补 | 待回填 | 待补 |

> Sprint 4 回顾投票与最终行动项待 Review 现场会后回填到 `docs/retro/sprint-4.md` 第四节，并同步本表。

## 关联证据

- `docs/lab8/README.md`、`运维手册v1.0.md`、`deploy-acceptance-checklist.md`、`metrics-mapping-reference.md`
- `docs/lab8/deploy-evidence/`（`compose-ps.txt`、`health-checks.txt`、`备份恢复日志.md`、`campus_overflow_2026-12-09.sql`）
- CI：`.github/workflows/ci.yml`
