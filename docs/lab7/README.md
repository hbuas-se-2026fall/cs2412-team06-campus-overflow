# Lab7 提交物归档（L7-T5）

> 对应课程 Lab 7「测试、代码评审与质量门禁」（第 13 周）。四项提交物逐条对应实体文件，来源可追溯到具体 PR 与 CI run。

## 一、SonarQube Dashboard 截图

| 项 | 内容 |
| --- | --- |
| 归档路径 | `docs/lab7/sonar-dashboard.png` |
| 来源任务 | L7-T4（从，issue #42 / PR #50） |
| 状态 | 已归档（2026-12-03，CI run #107） |
| 截图内容 | `CampusOverflow` / Overall code：**Quality gate Passed**、Coverage **45.2%**、Issues 12、Duplications 0.1%、Security issues 8、8.1k LOC、Version 0.1.0-SNAPSHOT |

截图不是手工截的，由 CI 里的 `scripts/ci/capture_sonar_dashboard.py` 在临时 SonarQube 容器上自动抓取：先调 `/api/measures/component` 取指标，改掉 admin 默认密码，Playwright 登录 → 打开 `/project/overview?id=campus-overflow` → 切到 `Overall Code` 页签 → 截图，全过程写 `sonar-capture.log`。归档 artifact 名为 `sonar-dashboard`，每次 CI 自动更新，换台机器也能复现同一张图。

同目录另存两份机器可读证据：

- `sonar-qualitygate.txt`：`/api/qualitygates/show?name=Lab7-Gate` 的原始返回，6 条条件（`new_coverage LT 70`、`new_reliability_rating GT 1`、`new_security_rating GT 1`、`new_duplicated_lines_density GT 3`、`new_security_hotspots_reviewed LT 100`、`new_violations GT 0`），`isDefault=true`。
- `sonar-measures.json`：本次扫描的指标快照（`coverage 45.2`、`line_coverage 40.6`、`branch_coverage 69.5`、`bugs 1`、`vulnerabilities 8`、`ncloc 8065`、`alert_status OK`）。

**口径提醒（重要）**：Sonar 与 JaCoCo 不是一把尺子。Sonar 的 45.2% 以 27 个模块全部源码（8065 行）为分母，含无单测的 infrastructure / interfaces / co-bootstrap 等模块；JaCoCo 只统计真正产出执行数据的 7 个模块，行覆盖 72.7%、指令覆盖 90.0%。补测后 Sonar 侧的 line_coverage 也从 35.2% 升到 40.6%、branch_coverage 从 58.6% 升到 69.5%。门禁只对**新增代码**判定，存量债（1 Bug + 8 Security issue、整体覆盖率偏低）已登记在 issue #39 / 后续重构任务，不在本 Lab 修复范围内。若把门禁改成整体口径（去掉 `new_` 前缀），当前必然红——这是有意保留的取舍，不是配置错误。

## 二、PR 评审记录（4 份 PDF）

| 文件 | PR | 评审人 | 结论 | 实质意见 |
| --- | --- | --- | --- | --- |
| `reviews/45-xh314159261.pdf` | #45 声誉域边界用例 | 王 `xh314159261` | APPROVED | 5 条主意见 + 2 条补充 |
| `reviews/46-baga1234-q.pdf` | #46 Checkstyle 门禁 + 评审清单 | PO `baga1234-q` | COMMENTED（合并后补评） | 5 条建议 + 1 条疑问 |
| `reviews/47-baga1234-q.pdf` | #47 契约测试 | PO `baga1234-q` | 3 轮：要求修改 → 要求修改 → 通过 | 一审 4 条阻塞、二审追加证据、终审 2 条确认 |
| `reviews/50-baga1234-q.pdf` | #50 SonarQube 门禁 | PO `baga1234-q` | CHANGES_REQUESTED | 4 条（B1–B4）+ 拆分建议 |

覆盖的跨成员配对：王 → 龙、PO → 王、PO → 何、PO → 从，共 4 组，满足 Lab7「≥4 次跨成员评审」。每份 PDF 首部列出 PR、作者、评审人、改动规模、合并提交与轮次，正文为 GitHub 评审原文，末尾附评审记录 ID 与链接，可直接追溯到原页面。

## 三、评审清单 v1.0

`docs/team/review-checklist.md`（4352 字符，PR #46 合入 main，commit `cf50799`）。六类主清单 C-01~C-06 / R-01~R-05 / T-01~T-05 / S-01~S-05 / P-01~P-04 / F-01~F-05 共 26 条，附录 A~D（DDD 边界、错误处理、文档与 DoD、前端专项），每条可被一条 PR 评论直接引用。

## 四、JaCoCo 覆盖率报告 HTML

入口：`docs/lab7/jacoco-report/index.html`（索引页列出各模块数字并链接到原样归档的 JaCoCo 报告）。

产出方式：`mvn -B -f backend/pom.xml verify -DskipITs`（JDK 21；本轮为补测后的数据，2026-12-03），各模块 `target/site/jacoco/` 整目录归档。

| 模块 | 指令覆盖 | 行覆盖 | 分支覆盖 |
| --- | --- | --- | --- |
| co-shared-kernel | 99.4% | 93.5% | 90% |
| co-identity-domain | 78.2% | 49.4% | 60% |
| co-qa-domain | 81.4% | 59.0% | 72% |
| co-qa-application | 98.0% | 84.4% | 75% |
| co-reputation-domain | 97.4% | 92.9% | 94% |
| co-reputation-application | 89.4% | 87.5% | 91% |
| co-discovery-domain | 75.3% | 54.9% | 73% |
| **合计（按行加权）** | **90.0%** | **72.7%** | — |

`co-identity-application`、`co-discovery-application` 本次构建没有产出执行数据，报告为空；`infrastructure` / `interfaces` / `co-bootstrap` 没有单元测试，未纳入统计。

**口径提醒**：父 pom 的 `jacoco:check` 用 JaCoCo 默认计数器 INSTRUCTION，阈值 `domain.coverage.minimum = 0.70`；Lab7 原文的「单测覆盖 ≥70%」按**行覆盖**判读。补测后两把尺子都已过线：**指令覆盖 90.0%、行覆盖 72.7%**（按全仓 27 模块 1385 行统计则为 73.3%，因为 co-bootstrap 258 行装配代码无单测）。

本轮补测明细（PR #53）：`co-shared-kernel` 由 11.9%/6.5% 提到 99.4%/93.5%（新增 `GuardTest`、`PageRequestTest`、`ActorTest`、`UtcTimeTest`，覆盖 `Guard` 文本校验与码点长度、四个领域异常的状态码映射、分页钳制与 `offset`/`totalPages`、角色判定、UTC 墙钟互转、事件 ID）；`co-reputation-application` 由 45.2%/34.7% 提到 89.4%/87.5%（新增 `LeaderboardServiceTest`、`ReputationQueryServiceTest`、`ReconciliationServiceTest`、`ReputationApiImplTest`，覆盖总榜/周期榜读路、积分字段仅本人与管理员可见、流水越权 403、对账 FF-8 差异检出、摘要兜底 0）。

## 未闭环项

- ~~#42（从，L7-T4 SonarQube 门禁）~~：PR #50 已按 issue 原文三条判据重做并合入 main（全量覆盖率导入、`Lab7-Gate` 门禁 + `wait=true` 阻塞、前端 `npm run lint` 进 CI），截图由 CI 自动抓取归档，issue 已关闭。
- ~~#43（PO，L7-T5）~~：四项提交物全部齐备，本目录即归档。
- **保留的存量债（不影响 Lab7 交付判据）**：Sonar 整体覆盖率 45.2%、1 Bug、8 Security issue 未清零，已转入 issue #39 与后续重构任务；门禁按新增代码口径判定，`wait=true` 保留不放松，PR 上 Sonar job 会随新增代码质量变红。
- Sonar job 的 29 秒失败曾被误读为 CI 配置问题：实际链路一直通（容器起来 → 报告上传 → 服务端处理 → 门禁返回 FAILED），红是因为门禁在判定存量代码，现已通过基线 + 增量两次扫描区分。

## 进度记录

见 `docs/实验进度记录.md` 的「Lab7 结项盘点（2026-12-03）」一节。
