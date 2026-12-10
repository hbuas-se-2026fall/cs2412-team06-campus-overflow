# Sprint 2 记录 — 前后端工程骨架与首个端到端接口

> 模板 C2。对应实验 Lab4（后端 DDD 骨架与 Q&A 核心）+ Lab5（前端工程与演示）。
> SM/记录：王（xh314159261）｜ 证据：`backend/`、`frontend/`、`docs/postman/`、`docs/adr/009`

## 1. 基本信息

| 项 | 内容 |
| --- | --- |
| Sprint 编号 | Sprint 2 |
| 起止日期 | 第 6–9 周（仓库提交：2026-10-26 ~ 2026-10-28；精确起讫日期待回填） |
| Sprint 目标（一句话） | 搭出可运行的前后端 DDD 工程骨架，打通发布问题等首个端到端链路 |
| 计划 / 完成工作量 | 工程任务卡按前后端两块拆分；后端多模块 + 前端工程化 + CI 骨架均并入 main（故事点未估点） |

## 2. Sprint 计划会

| Issue/任务 | 用户故事 / 任务 | 负责人 |
| --- | --- | --- |
| S2-BE-01 | Maven 多模块骨架：`co-identity` / `co-qa` / `co-reputation` / `co-discovery` / `shared` / `co-bootstrap`，按 domain/application/infrastructure/interface 四层分包，模块间只走 api 包 | 龙 / 何 |
| S2-BE-02 | Q&A 领域层与应用层用例（Question / Answer / Vote / Tag 聚合，32 个 REST 接口，前缀 `/api/v1`） | PO / 龙 |
| S2-BE-03 | Logback JSON 结构化日志 + Postman Collection 全链路请求 | 何 |
| S2-BE-04 | ADR-009 包结构与模块划分决策 | 龙 |
| S2-BE-05 | CI 阶段 5 集成测试 failsafe 只跑 `*IT`，排除单测；解除 S3 占位模块对流水线的阻断 | 王 / PO |
| S2-FE-01 | Vite + React + TypeScript 工程初始化，路径别名、QueryClient、API client 与拦截器、ErrorBoundary、AppShell 布局 | 从 |
| S2-FE-02 | 前端工程化：ESLint 9 flat config、Prettier、Husky pre-commit（`npm run lint` + `typecheck`） | 从 |
| S2-QA-01 | S2 Q&A 代码评审，产出评审报告 | 王 |

## 3. 燃尽图

见 `burndown/README.md`「Sprint 2」小节（任务卡剩余量计数；Insights 截图待补）。

## 4. Sprint 评审会与回顾会

**评审会**：后端六模块骨架与 Q&A 核心接口入库；前端 6 个页面（问题列表、问题详情、提问、登录、声誉排行榜、通知）工程化就位；前后端联调开发态 `/api` 代理到后端 8080，CSRF 走 cookie + `X-XSRF-TOKEN` 头；Postman 全链路请求留档 `docs/postman/运行结果.md`。演示录屏 `docs/demo/lab5-演示录屏.mp4` 入库。

**回顾会**：本 Sprint 未单独开正式 Retro；遗留问题（本机环境不齐、前端起步晚）在 Sprint 3 回顾中复盘。待补课堂记录。

## 5. 出勤

| 成员 | 计划会 | 评审会 | 回顾会 | 站会次数 |
| --- | --- | --- | --- | --- |
| 喻向鹏（PO） | 待补 | 待补 | — | 待补 |
| 王（SM/QA） | 待补 | 待补 | — | 待补 |
| 龙（后端） | 待补 | 待补 | — | 待补 |
| 何（后端） | 待补 | 待补 | — | 待补 |
| 从（前端） | 待补 | 待补 | — | 待补 |

## 关联证据

- 后端模块：`backend/co-identity`、`co-qa`、`co-reputation`、`co-discovery`、`co-shared-kernel`、`co-bootstrap`
- 前端工程：`frontend/src/{pages,components,api,stores}`
- `docs/postman/运行结果.md` 与 collection
- `docs/adr/009-包结构与模块划分.md`
- 评审报告：`docs/team/S2-QA评审.md`
- 演示录屏：`docs/demo/lab5-演示录屏.mp4`
