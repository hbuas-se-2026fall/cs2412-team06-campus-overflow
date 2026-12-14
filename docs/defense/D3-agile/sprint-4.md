# Sprint 4 记录 — CI/CD、容器化部署与上线

> 模板 C2。对应实验 Lab8（CI/CD、容器化部署与上线）。
> SM/记录：王（xh314159261）｜ 证据：`docs/lab8/`、`docs/retro/sprint-4.md`、`.github/workflows/ci.yml`

## 1. 基本信息

| 项 | 内容 |
| --- | --- |
| Sprint 编号 | Sprint 4 |
| 起止日期 | 2026 年 12 月 9 日 至 2026 年 12 月 10 日（对应教学第 14–15 周；12-14 为答辩材料定稿，不计入开发燃尽） |
| Sprint 目标（一句话） | 完成 Docker 容器化、CI/CD 流水线、监控告警与部署证据归档，输出可一键启动的部署版本 |
| 计划 / 完成工作量 | 仓库侧任务卡 5/5 完成（完成率 100%）；线上 URL、真实流量看板与服务器备份日志依赖课程测试服务器，作为外部环境项顺延；未估故事点 |

## 2. Sprint 计划会

- 时间：2026-12-09 实验课（Lab8 任务认领与一键启动/服务器阻塞对齐，约 30 分钟，具体以课堂记录为准）；出席：喻向鹏、王陈焓、龙晨、何宏鑫、从俊伟（五人）。

| Issue/任务 | 用户故事 / 任务 | 负责人 | 关联 PR / 证据 |
| --- | --- | --- | --- |
| L8-T1 | 容器化与编排：后端三阶段镜像、前端多阶段镜像、compose 六件套 healthcheck 与 `service_healthy` 启动顺序 | 喻向鹏 | #54（`99aa537`）；`deploy/backend.Dockerfile`、`frontend.Dockerfile`、`deploy/docker-compose.yml`、根 `compose.yaml` |
| L8-T2 | 监控告警：Prometheus 15s 采集、告警规则、Grafana 数据源与面板 provisioning | 喻向鹏 / 龙晨 | #54、#61；`deploy/prometheus.yml`、`prometheus-rules.yml`、`deploy/grafana/` |
| L8-T3 | CI/CD 流水线：`images` 推 GHCR、`deploy` SSH 部署 + Smoke Test、`compose-smoke` 无服务器演练；四步一键启动修复 | 喻向鹏 / 王陈焓 | #54、#55（`556abd1`）、#70；`.github/workflows/ci.yml` |
| L8-T4 | 部署证据归档 + 数据库备份：`mysqldump` 脚本 + 每日 03:00 cron + 14 天保留；`compose ps`/健康检查/备份恢复证据；指标↔面板↔告警对照表 | 何宏鑫 | #56（`50b8955`）；`deploy/backup/`、`docs/lab8/deploy-evidence/`、`metrics-mapping-reference.md` |
| L8-T5 | QA 部署验收清单：逐条核对编排/健康检查/反代/采集告警/备份恢复/流水线，区分本机已核与待线上项 | 王陈焓 | #57；`docs/lab8/deploy-acceptance-checklist.md` |

## 3. 燃尽图

Sprint 4 仓库侧 5 张任务卡：2026-12-09 #54/#55/#56 合并，完成容器、监控、流水线与备份（T1~T4）；2026-12-10 #57 验收清单及 #58~#79 一系列部署修复与证据归档合并，仓库侧清零。下图按 PR 合并时间重建（含理想参考线）；线上环境项不在 5 张仓库卡内。

![Sprint 4 燃尽图](burndown/sprint-4-burndown.png)

## 4. Sprint 评审会与回顾会

**评审会**（2026-12-10 实验课，五人出席）：容器化一次成型（后端非 root 最小运行时、前端 nginx 运行时）；监控装配自动化（起容器即出看板）；流水线分层清晰（后端/前端/Sonar/镜像/部署 Smoke/编排演练）；部署证据与备份留档；运维手册 v1.0、验收清单、指标对照表随代码入库。PO 验收结论：仓库侧 Lab8 五项任务接受；线上 URL、真实流量 Grafana 截图、线上 cron 备份日志因测试服务器未下发，登记为环境阻塞并在服务器到位后补验，不回退已合并的仓库交付物。

**回顾会**（2026-12-10 结项复盘，主持：王，五人出席；行动项票选明细以 `docs/retro/sprint-4.md` 现场记录为准）：

表 9　Sprint 4 回顾记录

| 做得好 | 待改进 | 行动项（负责人、落实时间/Sprint） |
| --- | --- | --- |
| 容器化与监控装配自动化，compose 健康检查与一键启动演示数据到位 | Lab8 多个 PR 合并时人工评审缺位，事后由 QA 补评审 | 王陈焓补齐 Lab8 三 PR 事后 QA 评审（答辩前，已随 D4/D5 材料归档） |
| 部署证据、备份恢复脚本、运维手册与验收清单随代码入库 | 线上证据受课程测试服务器下发时间阻塞；本机无 Docker/JDK21 | 服务器下发后由喻向鹏、王陈焓补线上 URL、真实流量与 cron 备份证据（运维阶段） |
| 5xx 告警 firing/resolved、面板与指标对照形成闭环 | 部分发件箱指标未接看板/告警；两套 compose 编排口径需对齐 | 龙晨、何宏鑫补发件箱指标面板/告警（后续排期）；王陈焓、从俊伟统一两套 compose 与反代口径（后续排期） |

- 完整纪要：`docs/retro/sprint-4.md`；匿名卡片：`docs/retro/sprint-4-sailboat.md`。
- 上一 Sprint 行动项落实：S3“QA 评审延续”由 #57 验收清单与 Lab8 事后评审落实；“环境走容器/CI”由 #54/#55/#70 与 `compose-smoke` 落实。

## 5. 出勤

表 10　Sprint 4 会议出勤

| 成员 | 计划会 | 评审会 | 回顾会 | 站会次数（留痕节点） |
| --- | --- | --- | --- | --- |
| 喻向鹏（PO） | ✅ | ✅ | ✅ | 2 |
| 王陈焓（SM/QA） | ✅ | ✅ | ✅ | 2 |
| 龙晨（后端） | ✅ | ✅ | ✅ | 2 |
| 何宏鑫（后端） | ✅ | ✅ | ✅ | 2 |
| 从俊伟（前端） | ✅ | ✅ | ✅ | 2 |

> 五人计划、评审与结项回顾均出席（SM 确认）；若结项回顾实际安排在答辩现场，日期以现场签到/纪要为准。站会“2”为有提交/PR 留痕的关键同步节点（2026-12-09、12-10），详见 `standups.md`。

## 关联证据

- `docs/lab8/README.md`、`运维手册v1.0.md`、`deploy-acceptance-checklist.md`、`metrics-mapping-reference.md`
- `docs/lab8/deploy-evidence/`（`compose-ps.txt`、`health-checks.txt`、`备份恢复日志.md`、`campus_overflow_2026-12-09.sql`）
- 告警与监控截图：`docs/lab8/`（5xx firing/resolved、Grafana 面板、CI run #149）
- CI：`.github/workflows/ci.yml`
- 燃尽：`burndown/sprint-4-burndown.png`；站会：`standups.md` Sprint 4 节
