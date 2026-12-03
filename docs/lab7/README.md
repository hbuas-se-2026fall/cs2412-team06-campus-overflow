# Lab7 提交物归档（L7-T5）

> 对应课程 Lab 7「测试、代码评审与质量门禁」（第 13 周）。四项提交物逐条对应实体文件，来源可追溯到具体 PR 与 CI run。

## 一、SonarQube Dashboard 截图

| 项 | 内容 |
| --- | --- |
| 归档路径 | `docs/lab7/sonar-dashboard.png` |
| 来源任务 | L7-T4（从，issue #42 / PR #50） |
| 当前状态 | **未归档** |

PR #50 尚未合并，分支上那张截图的 blob 仍是最早那版（`3bc0565`）：`Coverage 0.0%`、`Quality gate Passed`、项目名 `CampusOverflow :: Parent`，三个问题与评审意见（review `6067523011`）一一对应，不能作为提交物。合并前需要：

1. 覆盖率报告全模块导入（现 run #97 日志中 27 次模块扫描只有 12 次 `Importing report(s)`，15 次 `No coverage report can be found`）；
2. 质量门条件与现状对齐（`vulnerabilities = 0` 现状有 8 个 Security issue，需处置或标注）；
3. 重截一张 `Coverage` 非 0、项目名为 `CampusOverflow` 的 Dashboard。

此处留空位，等 #50 修好后补图。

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

产出方式：`mvn -B -f backend/pom.xml verify -DskipITs`（main `7e9ad34`，JDK 21），各模块 `target/site/jacoco/` 整目录归档。

| 模块 | 指令覆盖 | 行覆盖 | 分支覆盖 |
| --- | --- | --- | --- |
| co-shared-kernel | 11.9% | 6.5% | 15% |
| co-identity-domain | 78.2% | 49.4% | 60% |
| co-qa-domain | 81.4% | 59.0% | 72% |
| co-qa-application | 98.0% | 84.4% | 75% |
| co-reputation-domain | 97.4% | 92.9% | 94% |
| co-reputation-application | 45.2% | 34.7% | 33% |
| co-discovery-domain | 75.3% | 54.9% | 73% |
| **合计（按行加权）** | **77.1%** | **58.9%** | — |

`co-identity-application`、`co-discovery-application` 本次构建没有产出执行数据，报告为空；`infrastructure` / `interfaces` / `co-bootstrap` 没有单元测试，未纳入统计。

**口径提醒**：父 pom 的 `jacoco:check` 用 JaCoCo 默认计数器 INSTRUCTION，阈值 `domain.coverage.minimum = 0.70`，所以 CI 里的「覆盖率门禁」判的是**指令覆盖 77.1%**（已过）；Lab7 原文的「单测覆盖 ≥70%」通常按**行覆盖**判读，实测 **58.9%**，尚未达标。这两个数不是矛盾，是两把尺子，补测时应以行覆盖为准。

## 未闭环项

- #42（从，L7-T4 SonarQube 门禁）：PR #50 未合并，run #97 红在质量门 FAILED，覆盖率导入不完整，截图未更新。
- #39（龙，L7-T1 核心聚合 90%）：PR #45 已合并，reputation-domain 行覆盖 92.9%，issue 待关闭。
- #43（PO，L7-T5）：即本目录，Sonar 截图一项待 #50 完成后补齐。
- Sonar job 当前红不是代码债单一原因：覆盖率报告只进了 12/27 个模块是 CI 参数问题，须先修构建范围再判覆盖率。

## 进度记录

见 `docs/实验进度记录.md` 的「Lab7 结项盘点（2026-12-03）」一节。
