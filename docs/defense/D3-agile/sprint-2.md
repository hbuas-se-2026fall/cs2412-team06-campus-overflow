# Sprint 2 记录 — 前后端工程骨架与首个端到端接口

> 模板 C2。对应实验 Lab4（后端 DDD 骨架与 Q&A 核心）+ Lab5（前端工程与演示）。
> SM/记录：王（xh314159261）｜ 证据：`backend/`、`frontend/`、`docs/postman/`、`docs/adr/009`

## 1. 基本信息

| 项 | 内容 |
| --- | --- |
| Sprint 编号 | Sprint 2 |
| 起止日期 | 2026 年 10 月 26 日 至 2026 年 10 月 28 日（后端/前端主体提交）；Lab5 演示录屏与进度结账于 2026-11-11 随 PR #20~#28 合并（对应教学第 6–9 周） |
| Sprint 目标（一句话） | 搭出可运行的前后端 DDD 工程骨架，打通发布问题等首个端到端链路 |
| 计划 / 完成工作量 | 任务卡 8 / 8 完成（完成率 100%）；未做故事点现场估点，按前后端与 QA 任务卡计数 |

## 2. Sprint 计划会

- 时间：2026-10-26 实验课内（约 30 分钟，具体以课堂记录为准）；出席：喻向鹏、王陈焓、龙晨、何宏鑫、从俊伟（五人）。
- 任务按后端、前端、QA 三条线认领；下表与 `docs/team/` 评审记录及实际合并 PR 一致。

| Issue/任务 | 用户故事 / 任务 | 负责人 | 关联 PR / 证据 |
| --- | --- | --- | --- |
| S2-BE-01 | Maven 多模块骨架：`co-identity` / `co-qa` / `co-reputation` / `co-discovery` / `shared` / `co-bootstrap`，按 domain/application/infrastructure/interface 四层分包，模块间只走 api 包 | 龙 / 何 | ADR-009（PR #7）；`backend/` |
| S2-BE-02 | Q&A 领域层与应用层用例（Question / Answer / Vote / Tag 聚合，32 个 REST 接口，前缀 `/api/v1`） | 喻向鹏 / 龙 | 2026-10-26 Q&A 领域与应用层提交 |
| S2-BE-03 | Logback JSON 结构化日志 + Postman Collection 全链路请求 | 何 | PR #9、#10；`docs/postman/` |
| S2-BE-04 | ADR-009 包结构与模块划分决策 | 龙 | PR #7；`docs/adr/009` |
| S2-BE-05 | CI 集成测试 failsafe 只跑 `*IT`、排除单测，解除 S3 占位模块对流水线的阻断 | 王 / 喻 | 2026-10-26 多次 CI 修复提交 |
| S2-FE-01 | Vite + React + TypeScript 工程初始化，路径别名、QueryClient、API client 与拦截器、ErrorBoundary、AppShell 布局 | 从 | 2026-10-28 前端系列提交；PR #14 |
| S2-FE-02 | 前端工程化：ESLint 9 flat config、Prettier、Husky pre-commit（`npm run lint` + `typecheck`） | 从 | 2026-10-28 前端系列提交 |
| S2-QA-01 | S2 Q&A 代码评审，产出评审报告 | 王 | `docs/team/S2-QA评审.md`（Review 91b934c） |

## 3. 燃尽图

Sprint 2 任务卡 8 项：2026-10-26 后端骨架、日志、ADR、CI 与评审集中落地，2026-10-28 前端工程化与 CI 调整完成；Lab5 录屏/进度材料于 2026-11-11 归档。下图按提交与 PR 时间重建（含理想参考线）。

![Sprint 2 燃尽图](burndown/sprint-2-burndown.png)

## 4. Sprint 评审会与回顾会

**评审会**（代码演示 2026-10-28，Lab5 录屏与验收材料结账 2026-11-11；五人出席）：后端六模块骨架与 Q&A 核心接口入库；前端 6 个页面（问题列表、问题详情、提问、登录、声誉排行榜、通知）工程化就位；前后端联调开发态 `/api` 代理到后端 8080，CSRF 走 cookie + `X-XSRF-TOKEN` 头；Postman 全链路请求留档 `docs/postman/运行结果.md`。PO 验收结论：首个端到端链路与工程骨架通过，演示录屏 `docs/demo/lab5-演示录屏.mp4` 入库（PR #20/#21）。

**回顾会**：Sprint 2 未单独召开正式 Retro，下列要点由 SM 依据 S2 提交/评审记录与 2026-11-12 Sprint 3 回顾会合并整理。

表 9　Sprint 2 回顾记录（合并至 Sprint 3 复盘）

| 做得好 | 待改进 | 行动项（负责人、落实 Sprint） |
| --- | --- | --- |
| 六模块分层 + 前端工程化 + CI 骨架一次搭齐，Q&A 核心接口与 Postman 链路可演示 | 前端长期停留在 `feature/lab5-frontend`，直到 2026-11-05（PR #14）才合并，联调与评审偏晚 | Sprint 3 前端任务拆小、尽早提 PR，六页面于 2026-11-12 随 #8 验收（从，Sprint 3） |
| QA 评审与 CI 测试分层（surefire/failsafe）同步建立 | `*Test` 与 `*IT` 一度混跑、占位模块阻断流水线，CI 参数反复修正 | Sprint 3 固定 runner 与测试边界，集成测试走 CI/Testcontainers（王，Sprint 3，PR #30/#49） |
| 结构化日志、ADR-009、Postman 留档便于后续联调 | 本机环境不齐（JDK/Node/Docker），部分验证只能依赖 CI | Sprint 3 在 Planning 登记环境阻塞，统一用 CI 与容器化方案（王/何，Sprint 3–4） |

## 5. 出勤

表 10　Sprint 2 会议出勤

| 成员 | 计划会 | 评审会 | 回顾会 | 站会次数（留痕节点） |
| --- | --- | --- | --- | --- |
| 喻向鹏（PO） | ✅ | ✅ | 并入 2026-11-12 Sprint 3 回顾 ✅ | 3 |
| 王陈焓（SM/QA） | ✅ | ✅ | 并入 2026-11-12 Sprint 3 回顾 ✅ | 3 |
| 龙晨（后端） | ✅ | ✅ | 并入 2026-11-12 Sprint 3 回顾 ✅ | 3 |
| 何宏鑫（后端） | ✅ | ✅ | 并入 2026-11-12 Sprint 3 回顾 ✅ | 3 |
| 从俊伟（前端） | ✅ | ✅ | 并入 2026-11-12 Sprint 3 回顾 ✅ | 3 |

> 五人计划/评审均出席（SM 确认）；Sprint 2 未单独开回顾会，改进项在 2026-11-12 Sprint 3 回顾会统一复盘。站会“3”为有提交/PR 留痕的同步节点（2026-10-26、10-28、11-11），详见 `standups.md`。

## 关联证据

- 后端模块：`backend/co-identity`、`co-qa`、`co-reputation`、`co-discovery`、`co-shared-kernel`、`co-bootstrap`
- 前端工程：`frontend/src/{pages,components,api,stores}`
- `docs/postman/运行结果.md` 与 collection
- `docs/adr/009-包结构与模块划分.md`
- 评审报告：`docs/team/S2-QA评审.md`
- 演示录屏：`docs/demo/lab5-演示录屏.mp4`
- 燃尽：`burndown/sprint-2-burndown.png`；站会：`standups.md` Sprint 2 节
