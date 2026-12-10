# Sprint 3 记录 — 核心功能收口与测试质量门禁

> 模板 C2。对应实验 Lab6（核心特性端到端开发与 Sprint Review）+ Lab7（测试、代码评审与质量门禁）。
> SM/记录：王（xh314159261）｜ 证据：`docs/requirements/Sprint-3-Backlog.md`、`docs/team/Sprint3-Planning.md`、`docs/retro/sprint-3.md`、`docs/lab7/`

## 1. 基本信息

| 项 | 内容 |
| --- | --- |
| Sprint 编号 | Sprint 3 |
| 起止日期 | 第 10–13 周（仓库提交：2026-11-03 ~ 2026-12-03；收尾回顾会 2026-11-12，Lab7 质量门禁收尾 2026-12-03） |
| Sprint 目标（一句话） | 把投票、采纳、评论、标签、声誉、排行榜、搜索、通知收口为可演示闭环；补齐单元/契约/集成测试与 Checkstyle、JaCoCo、Sonar 质量门禁 |
| 计划 / 完成工作量 | Lab6 任务卡 9/9 完成；Lab7 任务卡 5 项落地（故事点未估点，以任务卡与合并 PR 计数） |

## 2. Sprint 计划会

### 2.1 核心功能收口（Lab6，S3-T0 ~ T8）

| Issue/任务 | 用户故事 / 任务 | 负责人 | 关联 Issue / PR |
| --- | --- | --- | --- |
| S3-T0 | Sprint 3 Backlog 锁定 + 看板 Sprint 列 + 覆盖率门禁 | PO 喻向鹏 | #6f960d1；issue #13 |
| S3-T1 | 跨模块事件链路单测：注册开户 / 投票增量 / 采纳结算 / 重复事件幂等 | 王 | issue #5；PR #33（`95c74e1`）`ReputationEventFlowTest` 10 用例 |
| S3-T2 | ADR《声誉异步结算与事件幂等》 | 龙 | PR #15；`docs/adr/011` |
| S3-T3 | ADR《跨上下文事件契约与 Outbox》 | 何 | PR #16；`docs/adr/010` |
| S3-T4 | 前端 UI 补完：评论提交、标签筛选、排行榜页、通知红点 | 从 | issue #8（2026-11-12 关闭） |
| S3-T5 | Postman 全链路验证（注册→登录→提问→回答→投票→采纳→搜索→通知） | 何 | PR #28；`docs/postman/运行结果.md` |
| S3-T6 | 跨模块协作 BUG 修复 ×2（采纳后列表缓存失效；注册事件幂等） | 龙 / 何 | issue #10；PR #18、#19；回归测试 PR #32（`a96f9fd`） |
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

## 3. 燃尽图

见 `burndown/README.md`「Sprint 3」小节（任务卡剩余量计数；Insights 截图待补）。

## 4. Sprint 评审会与回顾会

**评审会**（2026-11-12，25 分钟收尾实验课）：演示路线——登录 → 问题列表 → 打开问题 → 回答 + 评论（从）；投票改投/撤销 → 采纳 → 声誉 +15 → 通知红点（龙/何）；标签筛选 → 排行榜 → 搜索（从）。验收结论：US-001 ~ US-010、US-012 后端接口在 main 可演示；#8 前端 UI、#10 两个跨模块 BUG 验收关闭。Lab7 收尾：main CI 后端/前端/Sonar 三 job 绿，Sonar Dashboard 见 `docs/lab7/sonar-dashboard.png`，覆盖率 HTML 见 `docs/lab7/jacoco-report/`。

**回顾会**（主持：王）：
- 做得好：跨模块契约先行；reputation 端到端落地；CI 骨架稳定；文档/流程沉淀完整。
- 待改进：新仓迁移期 issue 号对不齐；前端联调起步晚；本机环境不齐（无 JDK21/Docker）；文档 PR 评审响应偏慢。
- 行动项：事件链路单测落地（王，#5）；CI 稳定性维护（王+龙，#30）；联调后补冒烟与 E2E 录屏（王/从，Sprint 4）；主持 Sprint 4 Planning（王，#12）。
- 完整纪要：`docs/retro/sprint-3.md`；匿名卡片：`docs/retro/sprint-3-sailboat.md`。

## 5. 出勤

| 成员 | 计划会 | 评审会 | 回顾会 | 站会次数 |
| --- | --- | --- | --- | --- |
| 喻向鹏（PO） | ✅ | ✅ | ✅ | 待补 |
| 王（SM/QA） | ✅ | ✅ | ✅ | 待补 |
| 龙（后端） | ✅ | ✅ | ✅ | 待补 |
| 何（后端） | ✅ | ✅ | ✅ | 待补 |
| 从（前端） | ✅ | ✅ | ✅ | 待补 |

> 回顾会 2026-11-12 五人到齐、无缺席；站会次数待从群聊记录导出回填。

## 关联证据

- Backlog：`docs/requirements/Sprint-3-Backlog.md`；Planning：`docs/team/Sprint3-Planning.md`
- Retro：`docs/retro/sprint-3.md`、`sprint-3-sailboat.md`
- 质量门禁产物：`docs/lab7/`（README、sonar-dashboard.png、jacoco-report/、reviews/ 4 份 PDF）
- 评审清单：`docs/team/review-checklist.md` v1.0
- 事件链路单测：`backend/co-reputation/.../ReputationEventFlowTest.java`
