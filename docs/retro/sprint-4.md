# Sprint 4 Retrospective 回顾纪要（Lab8 · QA/SM 王）

> 对应实验 Lab8 Step「Sprint Retrospective」。主持回顾，输出改进项并收尾。
> 主持：王（SM，xh314159261）｜ 记录：王 ｜ 周期：Sprint 4（Lab8：CI/CD、容器化部署与上线）
> 仓库：hbuas-se-2026fall/cs2412-team06-campus-overflow
> 状态：事实骨架已按 main 现状填写；参会投票、改进项票选待 Sprint 4 Review 现场会后回填（见第四节）。

## 一、参会人与时间

- **时间**：______（Sprint 4 收尾实验课），时长 25 分钟。
- **参会人（5 人）**：
  - 喻向鹏（PO，baga1234-q）
  - 王陈焓（SM + QA，xh314159261）
  - 龙（后端，long2005hawk）
  - 何（后端，bozhi0709）
  - 从（前端，NDGWCH666）
- **缺席**：______。
- **输入材料**：`docs/lab8/README.md` 提交物对照、看板 Issue 清单、Sailboat 匿名卡片（`sprint-4-sailboat.md`）、PR #54/#55/#56 列表与 CI 记录、`docs/lab8/deploy-acceptance-checklist.md`。

## 二、做得好的（顺风，下个迭代继续保持）

1. **容器化一次成型**：后端三阶段镜像（编译 → jlink 定制 JRE → alpine 最小运行时，非 root、无 JDK/源码/Maven）与前端多阶段镜像（node 构建 → nginx）随 #54 落地；根 `compose.yaml` 支持评委干净环境 `docker compose up -d` 本地构建，免 `.env`、免登录镜像仓库（#55）。
2. **监控装配自动化**：Prometheus 采集配置、5 条 SLO 告警规则、Grafana 数据源与 9 面板看板全部 provisioning 入库，起容器即出看板，无需手工导入；指标↔面板↔告警有对照表（#56 `metrics-mapping-reference.md`）。
3. **流水线分层清晰**：后端（Checkstyle/编译/单测/ArchUnit/覆盖率/集成）、前端（ESLint/类型/构建）、Sonar、镜像构建推送、部署 Smoke Test、无服务器编排演练 `compose-smoke` 各司其职；未配服务器时 `deploy` 自动跳过，不把流水线弄红。
4. **部署证据与备份留档**：六件套 `compose ps`、健康检查输出、备份/恢复演练日志与 20 表结构 sql 附件入 `docs/lab8/deploy-evidence/`；`mysqldump` 脚本 + 每日 03:00 cron + 14 天保留策略入库（#56）。
5. **文档跟随代码**：运维手册 v1.0、部署验收清单、指标对照表与编排/配置同 PR 入库，未欠文档账（章程第 3 节「文档跟着代码走」）。

## 三、待改进的（礁石/搁浅，需要解开）

1. **Lab8 PR 评审流程缺位**：#54、#55、#56 合并时未挂人工评审记录，与章程 DoD「PR 至少 1 人 Review 通过」和 Lab7 互评习惯不一致；本次由 QA 王事后补部署视角评审，后续部署/基础设施类 PR 应在合并前完成评审。
2. **线上证据受外部环境阻塞**：线上 URL、真实流量 Grafana 截图、线上 cron 备份日志都依赖课程测试服务器子域名与 SSH 凭据，仓库侧只能备好配置与本机演练证据，验收闭环要等环境下发。
3. **本机环境受限**：王/从本机无 Docker + JDK21，部署演练与集成测试只能在 CI 或何的容器栈上跑，QA 本地复核编排能力有限。
4. **部分自定义指标未接看板/告警**：`co_outbox_dead_letters`、`co_outbox_published_total`、`co_outbox_failed_total` 已注册暴露，但当前看板与告警规则尚未接入。
5. **两份编排口径需对齐**：根 `compose.yaml`（评委本地构建，默认 dev profile）与 `deploy/docker-compose.yml`（服务器拉 GHCR 镜像，prod profile，监控走 `observability` profile）在 profile、监控启用方式上不一致，后续应在文档里讲清两者用途边界，避免混淆。

## 四、下个迭代行动项（落到人和事）

> 现场投票后回填：每人 3 票，选出 2–3 项纳入收尾 Backlog。

| # | 行动项 | 责任人 | 验收标准 | 状态 |
| --- | --- | --- | --- | --- |
| 1 | 补齐 Lab8 三个 PR 的 QA 事后评审意见，归档到对应 PR 评论 | 王 | #54/#55/#56 各有 ≥1 条带位置的实质意见 | 进行中 |
| 2 | 服务器下发后：部署上线、补线上 `compose ps`/健康检查/Grafana 真实流量截图/线上备份日志，回填验收清单与本记录 | PO + 王 | `docs/lab8/` 提交物 1/2/3 条目状态转 ✅ | 待环境 |
| 3 | 把未接入的发件箱死信/发布/失败指标补进 Grafana 看板与告警 | 龙 / 何 | 看板出现对应面板，告警规则覆盖死信堆积 | 待排期 |
| 4 | 对齐根 compose 与 deploy compose 的 profile/监控口径，在运维手册补一节说明 | 王 + 从 | 手册明确本地构建与服务器部署两套编排的适用场景 | 待排期 |

## 五、数据支撑

- **Sprint 4 合并入 main 的 PR**：#54（容器化/编排/监控/流水线/运维手册，PO）、#55（一键启动修复，PO）、#56（部署证据 + 备份脚本/cron + 指标对照，何）。
- **CI 现状**：后端 / 前端 / Sonar job 在 main 通过；`images` job push 触发构建推送 GHCR；`deploy` job 待 `DEPLOY_HOST` 配置后生效；`compose-smoke` 在 main 上起整套编排并打流量、抓监控证据。
- **遗留 Issue**：新仓 open issue 为 0；未闭环项均为外部环境依赖（见进度记录 Lab8 遗留节）。

---

> 本纪要由王依据新仓库真实 PR / CI / 文档状态填写；Sailboat 匿名卡片底稿见 `sprint-4-sailboat.md`，不保留个人对应关系。现场投票结果与最终行动项在 Review 会后回填到第四节。
