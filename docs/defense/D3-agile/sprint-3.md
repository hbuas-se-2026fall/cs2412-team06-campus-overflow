# Sprint 3 记录 — 核心功能收口与测试质量门禁

> 模板 C2。对应实验 Lab6（核心特性端到端开发与 Sprint Review）+ Lab7（测试、代码评审与质量门禁）。
> SM/记录：王（xh314159261）｜ 证据：`docs/requirements/Sprint-3-Backlog.md`、`docs/team/Sprint3-Planning.md`、`docs/retro/sprint-3.md`、`docs/lab7/`

## 1. 基本信息

| 项 | 内容 |
| --- | --- |
| Sprint 编号 | Sprint 3 |
| 起止日期 | 2026 年 11 月 3 日 至 2026 年 12 月 3 日（对应教学第 10–13 周；Lab6 评审/回顾 2026-11-12，Lab7 质量门禁 2026-12-03 收尾） |
| Sprint 目标（一句话） | 把投票、采纳、评论、标签、声誉、排行榜、搜索、通知收口为可演示闭环；补齐单元/契约/集成测试与 Checkstyle、JaCoCo、Sonar 质量门禁 |
| 计划 / 完成工作量 | Lab6 任务卡 9/9、Lab7 任务卡 5/5，共 14/14 完成（完成率 100%）；未做全场故事点估点，以任务卡与合并 PR 计数，关键技术任务点数见 `product-backlog.md` |

## 2. Sprint 计划会

- 时间：2026-11-05 实验课（Sprint 3 Backlog 锁定与 70% 覆盖率门禁启用，约 45 分钟，具体以课堂记录为准）；出席：喻向鹏、王陈焓、龙晨、何宏鑫、从俊伟（五人）。
- 依赖与阻塞登记见 `docs/team/Sprint3-Planning.md`（前端分支合并、异常路径用例、本机 Docker/JDK21 环境、CI runner 等）。

### 2.1 核心功能收口（Lab6，S3-T0 ~ T8）

| Issue/任务 | 用户故事 / 任务 | 负责人 | 关联 Issue / PR |
| --- | --- | --- | --- |
| S3-T0 | Sprint 3 Backlog 锁定 + 看板 Sprint 列 + 覆盖率门禁 | PO 喻向鹏 | #4（`6f960d1`）；issue #13 |
| S3-T1 | 跨模块事件链路单测：注册开户 / 投票增量 / 采纳结算 / 重复事件幂等 | 王 | issue #5；PR #33（`95c74e1`）`ReputationEventFlowTest` 10 用例 |
| S3-T2 | ADR《声誉异步结算与事件幂等》 | 龙 | PR #15；`docs/adr/011` |
| S3-T3 | ADR《跨上下文事件契约与 Outbox》 | 何 | PR #16；`docs/adr/010` |
| S3-T4 | 前端 UI 补完：评论提交、标签筛选、排行榜页、通知红点 | 从 | issue #8（2026-11-12 关闭）；PR #14 |
| S3-T5 | Postman 全链路验证（注册→登录→提问→回答→投票→采纳→搜索→通知） | 何 | PR #28；`docs/postman/运行结果.md` |
| S3-T6 | 跨模块协作 BUG 修复 ×2（采纳后列表缓存失效；注册事件幂等） | 龙 / 何 | issue #10；PR #18、#19；回归测试 PR #32（`a96f9fd`）、#35 |
| S3-T7 | Sprint Review 演示稿 + 录屏（≤5 分钟） | PO 组织 / 从录制 | PR #20；`docs/demo/lab6-演示录屏.mp4` |
| S3-T8 | Sprint Retrospective 纪要 | 王 | issue #12；PR #29；`docs/retro/sprint-3.md` |

### 2.2 测试与质量门禁（Lab7，L7-T1 ~ T5）

| Issue/任务 | 任务 | 负责人 | 评审人 | 关联 PR |
| --- | --- | --- | --- | --- |
| L7-T1 | 核心聚合覆盖率冲 90%+：`ReputationRulebook` / `ReputationAccount` / `Bounty`，副作用断言 | 龙 | 王 | #45（`592b0a0`，reputation-domain 行覆盖 92.9%） |
| L7-T2 | 契约测试：`GET /api/v1/leaderboard` 四档，Spring Cloud Contract provider 侧；qa 应用层补测 | 何 | PO | #47（`63a0885`，failsafe `Tests run: 5`） |
| L7-T3 | Checkstyle 插件 + 规则集 + CI 风格检查；评审清单 v1.0 六类编号条目 | 王 | 何 | #46（`cf50799`）；镜像回归 #49（`805e50a`） |
| L7-T4 | SonarQube 质量门 + `sonar-project.properties` + CI Sonar 步骤；前端 ESLint 进 CI | 从 | 龙 | #50（`3d26735`） |
| L7-T5 | 四项提交物归档：`docs/lab7/` 索引、Sonar 截图、JaCoCo HTML、评审 PDF | PO | 从 | #52（`5b3c0da`）；覆盖率收尾 #53（`f311482`） |

## 3. 燃尽图与看板

Sprint 3 共 14 张任务卡（Lab6 九项 + Lab7 五项）：2026-11-12 Lab6 结账后剩 Lab7 五项，2026-11-26 契约/风格/覆盖率主体合并后剩 Sonar 与归档约两项，2026-12-03 全部完成。下图按 Issue 关闭与 PR 合并时间重建（含理想参考线），每日明细与口径见 `burndown/README.md`。

![Sprint 3 燃尽图](burndown/sprint-3-burndown.png)

**Sprint 3 看板收尾截图**：GitHub Organization Project「CampusOverflow Sprint看板」（`orgs/hbuas-se-2026fall/projects/19`）Sprint 3 视图，收尾状态 Todo 0 / In Progress 0 / In Review 0 / Done 14，可见 S3-T1~T8 等任务卡及关联 PR；截图导出时间 2026-12-14 23:01（含系统日期与项目地址）。

![Sprint 3 看板收尾状态（Done 14，2026-12-14 导出）](screenshots/sprint-3-board-20261214.png)

## 4. Sprint 评审会与回顾会

**评审会**（2026-11-12 收尾实验课，五人出席）：演示路线——登录 → 问题列表 → 打开问题 → 回答 + 评论（从）；投票改投/撤销 → 采纳 → 声誉 +15 → 通知红点（龙/何）；标签筛选 → 排行榜 → 搜索（从）。PO 验收结论：US-001 ~ US-010、US-012 后端接口在 main 可演示，接受；#8 前端 UI、#10 两个跨模块 BUG 验收关闭。US-008 标签筛选仍有部分参数缺口，按 Backlog 顺延并在 Sprint 4/后续补齐。Lab7 收尾：main CI 后端/前端/Sonar 等作业全绿，Sonar Dashboard 见 `docs/lab7/sonar-dashboard.png`，覆盖率 HTML 见 `docs/lab7/jacoco-report/`（D4 已自包含归档至 `docs/defense/D4-coverage/`）。

**回顾会**（2026-11-12，主持：王，五人出席）：

表 9　Sprint 3 回顾记录

| 做得好 | 待改进 | 行动项（负责人、落实 Sprint） |
| --- | --- | --- |
| 跨模块契约（ADR-010/011）先行，声誉异步结算与事件幂等端到端落地 | 新仓迁移期 issue/PR 编号对不齐，早期记录需事后对齐 | 以课程仓为唯一事实源，文档迁移与编号映射留档（王，Sprint 3，PR #29/#33） |
| CI 骨架稳定，测试分层、Checkstyle、JaCoCo 门禁与 Sonar 质量门逐步补齐 | 前端联调起步晚；本机环境不齐（无 JDK21/Docker），集成测试依赖 CI | 前端拆小任务尽早提 PR（从，Sprint 3 已落实 #8/#14）；环境问题走 CI/Testcontainers（王，Sprint 3–4） |
| 文档、评审清单、Postman 与 Retro 纪要沉淀完整 | 文档类 PR 评审响应偏慢；覆盖率历史欠账集中在 Lab7 补 | 评审配对与 QA 事后评审机制延续到 Sprint 4（王，Sprint 4）；覆盖率门禁固化到各 domain 模块（王/龙，Sprint 3） |

- 完整纪要：`docs/retro/sprint-3.md`；匿名帆船卡片：`docs/retro/sprint-3-sailboat.md`。
- 上一 Sprint 行动项落实：S2“前端尽早提 PR”由 #14/#8 落实；“CI 测试分层”由 #30/#46/#49 落实；“环境走容器/CI”在 Sprint 4 由 compose 与镜像作业进一步落实。

## 5. 出勤

表 10　Sprint 3 会议出勤

| 成员 | 计划会 | 评审会 | 回顾会 | 站会次数（留痕节点） |
| --- | --- | --- | --- | --- |
| 喻向鹏（PO） | ✅ | ✅ | ✅ | 8 |
| 王陈焓（SM/QA） | ✅ | ✅ | ✅ | 8 |
| 龙晨（后端） | ✅ | ✅ | ✅ | 8 |
| 何宏鑫（后端） | ✅ | ✅ | ✅ | 8 |
| 从俊伟（前端） | ✅ | ✅ | ✅ | 8 |

> 计划会 2026-11-05、评审与回顾会 2026-11-12，五人到齐、无缺席（SM 确认，回顾纪要同载）。站会“8”为有提交/PR 留痕的关键同步节点（11-03、11-04、11-05、11-11、11-12、11-19、11-26、12-03），实验课口头站会未逐条留档，详见 `standups.md`。

## 关联证据

- Backlog：`docs/requirements/Sprint-3-Backlog.md`；Planning：`docs/team/Sprint3-Planning.md`
- Retro：`docs/retro/sprint-3.md`、`sprint-3-sailboat.md`
- 质量门禁产物：`docs/lab7/`（README、sonar-dashboard.png、jacoco-report/、reviews/ 4 份 PDF）；D4 归档：`docs/defense/D4-coverage/`
- 评审清单：`docs/team/review-checklist.md` v1.0
- 事件链路单测：`backend/co-reputation/.../ReputationEventFlowTest.java`
- 看板截图：`screenshots/sprint-3-board-20261214.png`；燃尽：`burndown/sprint-3-burndown.png`
