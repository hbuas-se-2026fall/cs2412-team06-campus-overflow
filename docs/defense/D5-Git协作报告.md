# D5 Git/GitHub 协作报告（CampusOverflow）

> 对应答辩材料 **D5 Git 协作报告**（模板 E）。负责人：SM+QA 王（xh314159261）。
> 统计口径：提交数为 `git shortlog --no-merges main` 结果；PR / Review / Issue 精确数以 GitHub 面板与 `gh` CLI 为准，本地取不到的项在表内标「待补」，未编造。

## 一、仓库基本信息（表 18）

| 项目 | 内容 |
| --- | --- |
| 仓库地址 | https://github.com/hbuas-se-2026fall/cs2412-team06-campus-overflow |
| 最终标签 | `v1.0-final`（当前指向 `c47342b`，即 #59；**待复核**：main 已推进到 #63，按规范功能冻结后应把标签对齐到最终 main 提交） |
| main 分支保护规则 | 待补截图（Settings → Branches）：禁止直接推送 main、合并须经评审、CI 须通过。本地无法读取分支保护设置 |
| 总提交数（不含合并提交） | **98** |
| 合并提交数 | 34 |
| 已合并 PR 数 | 本地 git 历史可识别约 **48** 个（merge commit + squash 标题编号）；精确数以 GitHub Pull requests 面板为准 |
| 关闭 Issue 数 | 待补（需 `gh issue list --state closed` 或面板导出） |

> 远程约定：`new` = 团队主仓（hbuas-se-2026fall/...）；`origin` = 早期个人 fork（baga1234-q/team-project），项目中期起统一向主仓提分支与 PR。

## 二、分支策略

采用 **GitHub Flow**：`main` 为长期集成分支，所有功能 / 修复 / 文档在短生命周期分支上完成，通过 PR + CI + 评审后合回 main。

分支命名规则为 `type/topic`，类型与实际分支对应：

| 类型 | 用途 | 实例（远端分支） |
| --- | --- | --- |
| `feature/` | 功能开发、需求实现 | `feature/lab7-reputation-coverage`、`feature/lab8-frontend-check`、`feature/lab8-deploy` |
| `fix/` | 缺陷修复 | `fix/long-user-registered-idempotent`、`fix/lab8-runtime-bugs`、`fix/logback-console-pattern` |
| `docs/` | 文档、过程证据、答辩材料 | `docs/lab7-deliverables`、`docs/defense-d3-agile`、`docs/defense-d4-test-report` |
| `chore/` | 工程配置、依赖、环境 | `chore/one-click-start` |
| `test/` | 测试补充 | （随 feature 分支内 `test:` 提交推进） |

分支生命周期：单个 Sprint 内从 main 切出，合入 main 后删除；未合并的实验分支保留在远端备查。

## 三、提交规范

中后期采用**约定式提交（Conventional Commits）**，格式：`type(scope): 描述 (#PR)`。

- 提交标题关联 PR 编号；Issue 追溯在 PR 描述中用 `Closes #编号` 关联（仓库早期提交未统一在正文使用 `Closes` 关键字，属待改进项）。
- 提交前缀分布（98 条不含合并提交）：

| 前缀 | 数量 | 说明 |
| --- | --- | --- |
| `docs` | 46 | 过程记录、设计文档、验收清单、答辩材料 |
| `fix` | 9 | 缺陷修复 |
| `feat` | 8 | 功能实现 |
| `test` | 6 | 测试补充 |
| `ci` | 5 | 流水线与门禁调整 |
| `chore` | 2 | 工程配置 |
| 早期非规范（Update / Add / Implement / Refactor 等） | 22 | 项目起步阶段，未统一前缀 |

示例：

```
feat(question): 支持为问题添加 1–5 个标签 (#12)
fix(vote): 修复重复投票导致票数错误 (#18)
test(reputation): 补充事件链路幂等与边界用例 (#33)
docs(defense): D3 敏捷过程证据包 (#62)
```

## 四、成员贡献统计（表 19）

> 提交数为本地 git 历史统计；合并 PR 数、参与 Review 的 PR 数、有实质意见的 Review 数、关闭 Issue 数需 GitHub 面板 / `gh` CLI 导出，标「待补」。

| 成员 | GitHub 账号 | 角色 | 提交数（不含合并） | 合并 PR 数 | 参与 Review 的 PR 数 | 有实质意见的 Review 数 | 关闭 Issue 数 | 主要负责模块 / 目录 |
| --- | --- | --- | --- | --- | --- | --- | --- | --- |
| 喻向鹏 | `baga1234-q`（含同邮箱本地账号「挖掘机」） | PO | 23 + 19 = **42** | 待补 | 待补 | 待补 | 待补 | 后端 `backend/`、前端 `frontend/`、`docs/` |
| 从 | `NDGWCH666` | 前端 | **24** | 待补 | 待补 | 待补 | 待补 | 前端 `frontend/`、`docs/` |
| 何 | `bozhi0709` | 后端（部署 / 监控） | **14** | 待补 | 待补 | 待补 | 待补 | 后端 `backend/`、`deploy/`、`docs/` |
| 王陈焓 | `xh314159261` | SM + QA | **11** | 待补 | 待补 | 待补 | 待补 | 测试 `backend/**/src/test/`、`docs/`、`.github/`（CI 门禁） |
| 龙 | `long2005hawk` | 后端 | **7** | 待补 | 待补 | 待补 | 待补 | 后端 `backend/`、`docs/` |
| **合计** | — | — | **98** | 约 48（待面板核实） | 待补 | 待补 | 待补 | — |

### 王（SM+QA）提交一览（可核验）

| 日期 | 提交 | 关联 PR |
| --- | --- | --- |
| 2026-12-10 | docs(defense): D3 敏捷过程证据包 | #62 |
| 2026-12-10 | docs(lab8): QA 部署验收清单与 Sprint4 收口文档 | #57 |
| 2026-11-26 | fix(ci): 镜像构建带入 checkstyle 规则集配置 | #49 |
| 2026-11-26 | chore(quality): 接入 Checkstyle 门禁并落地评审清单 v1.0 | #46 |
| 2026-11-12 | test+docs: 事件链路单测落地 + Retro/Planning 对齐新仓库事实 | #33 |
| 2026-11-12 | docs: Lab6 迁移——Retro 纪要 / 事件链路规约 / Sailboat / Sprint3 Planning | — |
| 2026-10-26 | ci: 阶段 5 补 `-Dsurefire.failIfNoSpecifiedTests=false`（修正参数名） | — |
| 2026-10-26 | docs: S2 Q&A 代码评审报告（评审 91b934c） | — |
| 2026-10-26 | ci: 阶段 5 改用 `-Dtest=!*Test` 排除单测，确保 failsafe 只跑 *IT | — |
| 2026-10-26 | ci: 单元测试限定已实现上下文，解除 S3 占位模块对验收流水线的阻断 | — |
| 2026-10-22 | docs: 自我介绍 | — |

## 五、可复现统计命令

在仓库根目录执行（GitHub CLI 用于 PR / Review / Issue 统计）：

```bash
# 每人提交数（不含合并提交）
git shortlog -sne --no-merges main

# 已合并 PR 按作者统计
gh pr list --state merged --limit 500 \
  --json author --jq '.[].author.login' | sort | uniq -c

# 每人提交的 Review 次数
gh pr list --state merged --limit 500 --json number --jq '.[].number' \
  | xargs -I % gh api repos/{owner}/{repo}/pulls/%/reviews \
      --jq '.[].user.login' | sort | uniq -c

# 按日期统计提交分布
git log --no-merges --date=short --pretty=format:'%ad' main | sort | uniq -c
```

## 六、Code Review 示例（表 20）

| PR | 作者 | 评审人 | 评审意见摘要 | 作者的修改 | 修改提交 |
| --- | --- | --- | --- | --- | --- |
| #56（分支 `feature/lab8-deploy-evidence`，部署备份脚本） | 待面板核实（部署方向） | 王 `xh314159261` | 备份脚本口令通过 `docker exec sh -c` 命令行拼接，会出现在进程列表与命令日志中；建议改用 `MYSQL_PWD` 环境变量或 `--defaults-extra-file` 外置口令，不在命令行明文落盘 | 备份口令改为环境变量 / 配置文件注入，命令行不再拼接明文口令 | 待补提交链接 |
| 早期 S2 Q&A 评审（评审提交 `91b934c`，对应王「S2 Q&A 代码评审报告」） | 待面板核实（后端方向） | 王 `xh314159261` | 评审报告归档于 `docs/lab7/reviews/`；关注点为越权校验、参数校验与缓存失效。具体逐条意见与作者修改：待回填 | 待回填 | 待回填 |

> 说明：PR #54 / #55 / #56 上王提交了三条事后 QA 评审评论；完整 Review 时间线与逐条意见需从 GitHub Reviews 面板导出补全。

## 七、提交时间分布

`git log --no-merges` 按日期统计（提交数）：

| 日期 | 提交数 | 大致阶段 |
| --- | --- | --- |
| 2026-10-22 | 16 | Sprint 1 / 起步 |
| 2026-10-26 | 8 | Sprint 1 收尾 |
| 2026-10-28 | 17 | Sprint 2 |
| 2026-11-03 | 1 | Sprint 2 |
| 2026-11-04 | 3 | Sprint 2 |
| 2026-11-05 | 9 | Sprint 2 |
| 2026-11-11 | 14 | Sprint 3 |
| 2026-11-12 | 8 | Sprint 3 |
| 2026-11-19 | 4 | Sprint 3 |
| 2026-11-26 | 4 | Sprint 4（质量门禁 / 评审） |
| 2026-12-03 | 4 | Sprint 4（部署 / 监控） |
| 2026-12-09 | 3 | 收口 |
| 2026-12-10 | 7 | 答辩材料 |

- 提交分散在 13 个日期段，覆盖 4 个 Sprint，非期末集中突击；每个 Sprint 都有对应提交与 PR 落库。
- **待补截图**：GitHub Insights → Contributors 与 Commit activity（须带仓库名与日期）。

## 八、协作问题复盘

**案例：早期个人 fork 与上游 main 分叉导致的合并对齐**

- **现象**：项目起步阶段部分成员从个人 fork（`baga1234-q/team-project`）提 PR，历史中出现两条 `Merge branch 'main' of https://github.com/baga1234-q/team-project`，即个人分支与上游主仓分叉后再合并。
- **原因**：fork 模式下各自本地基于旧基线开发，未频繁同步上游 main，合并时双方已有不同提交，产生分叉需要手动对齐。
- **解决过程**：合并提交时将个人分支改动与上游 main 逐条对齐后合入；中期起把开发统一迁到团队主仓的 `feature/` 分支，废弃 fork 提交流程。
- **预防措施**：
  1. 所有功能在主仓短生命周期分支上开发，PR 前先 `rebase main`；
  2. PR 须 CI（后端 / 前端 / Sonar）通过、经评审后再合并；
  3. 分支按 `type/topic` 命名，合入后删除，避免长期悬挂分支。

## 九、待补清单

- [ ] 分支保护规则截图（禁止直推 main、评审批准、CI 门禁）
- [ ] 每人合并 PR 数 / Review 数 / 实质 Review 数 / 关闭 Issue 数（`gh` CLI 或面板导出）
- [ ] Insights Contributors、Commit activity 截图
- [ ] 表 20 第二个 Review 案例的逐条意见、作者修改与提交链接
- [ ] 复核并把 `v1.0-final` 标签对齐到最终 main 提交
