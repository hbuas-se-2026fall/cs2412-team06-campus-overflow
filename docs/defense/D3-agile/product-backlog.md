# C1 产品待办列表（Product Backlog）

> 模板 C 表 6。优先级采用 MoSCoW：Must（必须有）/ Should（应该有）/ Could（可以有）/ Won't（暂不做）。
> 故事点：未做全场现场估点，仅 US-009、US-010 两条用户故事与四个技术任务由 PO 于 2026-12-10 补估（Fibonacci 1/2/3/5/8），
> 其余记「—」；技术任务的点数见文末「技术任务补估」一节。状态以 main 分支与看板为准。原始 Backlog 见 `docs/team/Product-Backlog.md`、`docs/requirements/Sprint-1-Backlog.md`、`docs/requirements/Sprint-3-Backlog.md`。

| ID | 用户故事 | 验收标准（Given-When-Then） | 优先级 | 故事点 | Sprint | 状态 | 负责模块 / 角色 | 关联 Issue / PR |
| --- | --- | --- | --- | --- | --- | --- | --- | --- |
| US-001 | 作为游客，我想注册并登录系统，以便进入问答社区 | Given 未登录用户；When 提交用户名+密码注册或登录；Then 密码加密存储，登录跳转问题列表页；未登录不能提问/回答/投票 | Must | — | S2 | ✅ | identity 后端 / 前端（初始框架提供） | 初始框架；登录/注册页随前端并入 main |
| US-002 | 作为登录学生，我想发布带标签的问题，以便同学按主题找到它 | Given 已登录；When 提交标题（≥10 字）、正文（Markdown）与 1–5 个标签；Then 提示发布成功并跳详情页，问题出现在最新列表首位 | Must | — | S2 | ✅ | qa 后端 / 前端 | Gherkin 场景见 `docs/requirements/验收用例-Gherkin.md` |
| US-003 | 作为游客，我想浏览问题列表，以便了解社区最新讨论 | Given 系统已有若干问题；When 打开列表首页；Then 最新发布置顶，显示标题/作者/时间/回答数/浏览数，分页每页 20 条 | Must | — | S2 | ✅ | qa 后端 / 前端 | 列表页随 #8 前端 UI 验收 |
| US-004 | 作为用户，我想查看问题详情和全部回答 | Given 已打开某问题；When 进入详情页；Then 显示完整内容，回答按票数排序，含作者与发布时间 | Must | — | S2 | ✅ | qa 后端 / 前端 | 详情页随 #8 前端 UI 验收 |
| US-005 | 作为登录用户，我想对问题发表回答 | Given 已登录且在问题详情页；When 输入正文提交；Then 回答即时显示在列表；提问者本人不能回答自己的问题 | Must | — | S2 | ✅ | qa 后端 / 前端 | Gherkin 场景见验收用例文档 |
| US-006 | 作为登录用户，我想给问题/回答点赞或点踩 | Given 已登录；When 对一条内容投票；Then 每人每内容限投 1 票，显示总票数，改投/撤票时票数相应增减，重复投票无效 | Should | — | S3 | ✅ | qa 后端 / 前端 | `VoteService`；投票 UI 随 #8 验收 |
| US-007 | 作为提问者，我想采纳一个最佳回答 | Given 我是提问者且问题未采纳；When 点击采纳；Then 该回答置顶并标记，回答者声望 +15；非提问者无权采纳 | Should | — | S3 | ✅ | qa 后端 / 前端 | 采纳权限与事件链路；PR #18 缓存失效修复（旧仓号） |
| US-008 | 作为用户，我想给问题打标签并按标签筛选 | Given 问题带预设标签；When 在列表按标签筛选；Then 命中该标签下全部问题 | Should | — | S3 | 🟡 | qa 后端 / 前端 | 热门标签接口可用；列表标签筛选参数部分缺口，见 Sprint3 遗留 |
| US-009 | 作为用户，我的声誉分随投票和采纳动态变化 | Given 内容被赞/被踩/被采纳；When 声誉结算事件到达；Then 被赞 +10、被踩 −2、被采纳 +15，每日正向投票上限 200，教师开户 1000；主页显示声誉分 | Should | 8 | S3 | ✅ | reputation 后端（龙）/ 前端 | 规则以 `ReputationRulebook` 为准；PR #32、#35、#45；事件链路单测 PR #33；issue #5 |
| US-010 | 作为用户，我想查看声誉排行榜 | Given 多名用户有声誉分；When 打开排行榜；Then 按声誉排序显示 Top 50，含排名、用户名、声誉分，支持周/月/学期档 | Could | 5 | S3 | ✅ | reputation/discovery 后端 / 前端 | 契约测试 PR #47；排行榜页随 #8 验收 |
| US-011 | 作为用户，我想按关键词搜索问题 | Given 已发布问题含标题/正文；When 输入关键词；Then 按相关度排序返回命中结果 | Could | — | S3 | ✅ | discovery 后端（何）/ 前端 | `SearchQuery` 词项切分、Jaccard 相关排序；搜索 UI 随 #8 验收 |
| US-012 | 作为用户，我想收到回答/采纳/投票通知 | Given 我是被通知人；When 发生回答、采纳、投票事件；Then 右上角显示未读数，点击跳转对应页面 | Could | — | S3 | ✅ | discovery 后端（何）/ 前端 | 通知中心与已读；通知红点随 #8 验收 |

## 状态备注

- **业务功能**：US-001 ~ US-012 后端接口在 main 可演示；前端 6 页面于 issue #8（2026-11-12）验收关闭。
- **部署上线**：上述功能的线上可访问 URL、真实流量看板仍阻塞于课程测试服务器下发，见 Sprint 4 遗留项，不影响功能完成状态。
- **Won't（暂不做）**：标签独立标签页、回答者不可自答的强拦截（可选）等列入后续迭代，未排入任一 Sprint 承诺。

## 技术任务补估（PO 确认，2026-12-10）

> 以下为技术任务（Issue），非用户故事，因此不编 US 编号；D8《个人贡献声明》里按 Issue 号引用。
> 估点依据为已合并交付物，非现场估点。

| Issue | 任务 | 点数 | 估点依据 |
| --- | --- | --- | --- |
| —（S3 增强，无 US 编号） | 悬赏（Bounty）：发起/关闭/发放三类事件、余额扣减、`BountyController` | 5 | `Bounty`、`BountyService`（127 行）、`BountyOpened/Closed/Awarded` 事件、JPA 持久化、接口层；前端发起对话框仍为 `prompt()` 占位 |
| #40 | L7-T2 契约测试 + qa 应用层覆盖（何） | 5 | `spring-cloud-contract-maven-plugin` 接入 + 4 条 leaderboard 契约与 provider 基类；`co-qa-application` 行覆盖 27.2% → ≥70%（5 个 service 缺口） |
| #10 | S3-T6 BUG 修复 ×2（龙/何） | 2 | `accept()` 补 `listCache.invalidateAll()`；`UserRegisteredEvent` 处理器补幂等判断；各含回归测试与修复台账 |
| #9 | S3-T5 Postman 全链路验证（何） | 2 | collection 11 个请求（新补 5 个）+ `docs/postman/运行结果.md` 10 步状态码与响应片段，含评审修正 |
| #7 | S3-T3 ADR《跨上下文事件契约与 Outbox》 | 1 | 单篇 ADR，`docs/adr/010-跨上下文事件契约与Outbox.md`，PR #16 合并 `a38fef9` |

合计 15 点（含 US-009 的 8 点、US-010 的 5 点，本轮由 PO 补估的共 28 点）。
