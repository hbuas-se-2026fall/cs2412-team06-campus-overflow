# D5 Git/GitHub 协作报告（CampusOverflow）

> 对应答辩材料 **D5 Git 协作报告**（模板 E）。负责人：SM+QA 王陈焓（`xh314159261`）。
> 统计口径：提交数为 `git shortlog --no-merges`（截至 `main` `1f110ee`，2026-12-14）；PR / Review / Issue 数由 GitHub REST API 对主仓全量 PR 逐条统计（同一 PR 多轮评审按 PR 去重）。统计范围为团队主仓 `hbuas-se-2026fall/cs2412-team06-campus-overflow`；早期个人 fork 与文档式评审不计入 API 口径，另在文中说明。

## 一、仓库基本信息（表 18）

| 项目 | 内容 |
| --- | --- |
| 仓库地址 | https://github.com/hbuas-se-2026fall/cs2412-team06-campus-overflow |
| 最终标签 | `v1.0-final` 指向 `a55e67b`（已含功能冻结后的缺陷修复 #77 与 Lab8 证据 #74–#80）。标签之后仅合入 D8 个人声明等答辩文档（#81），无代码 / 配置变更，按“冻结后只修缺陷”的约定**不移动代码标签** |
| main 分支保护规则 | 课程组织仓库由教师 / 组织管理员统一管理，学生账号访问 Settings → Branches 与保护规则 API 均返回 **404（无管理权限）**，无法自行截图或确认规则。该项需仓库 Owner / 教师提供 `D5-branch-protection.png`；若答辩前仍无法取得，以本报告第四、六节的 PR 评审记录与 CI 必需检查（后端 / 前端 / Sonar）作为“合并前评审与流水线通过”的旁证，不伪造保护规则截图 |
| 总提交数（不含合并提交） | **119**（合并提交 43 个，不计入） |
| 合并的 PR 数 / 关闭的 Issue 数 | **66** 个 PR 已合并（另有 1 个 PR 仍 open）；**15** 个 Issue 已关闭（不含 PR） |

> 远程约定：`new` = 团队主仓（`hbuas-se-2026fall/...`）；`origin` = 早期个人 fork（`baga1234-q/team-project`）。项目中期起统一向主仓提分支与 PR，fork 提交流程废弃（见第八节复盘）。

## 二、分支策略

采用 **GitHub Flow**：`main` 为长期集成分支，所有功能 / 修复 / 文档在短生命周期分支上完成，通过 PR + CI + 评审后以 squash 方式合回 main。

分支命名规则为 `type/topic`，与实际分支对应：

| 类型 | 用途 | 实例（远端分支） |
| --- | --- | --- |
| `feature/` | 功能开发、需求实现 | `feature/lab7-reputation-coverage`、`feature/lab8-frontend-check`、`feature/lab8-deploy`、`feature/lab8-deploy-evidence` |
| `fix/` | 缺陷修复 | `fix/long-user-registered-idempotent`、`fix/lab8-runtime-bugs`、`fix/web-healthcheck` |
| `docs/` | 文档、过程证据、答辩材料 | `docs/lab7-deliverables`、`docs/defense-d3-agile`、`docs/defense-d8-wang-final` |
| `chore/` | 工程配置、依赖、环境 | `chore/one-click-start`、`chore/sonar-quality-gate` |
| `test/` | 测试补充 | 随 `test(...)` 提交与 `feature/` 分支推进（如 #33、#47） |

分支生命周期：单个 Sprint 内从最新 `main` 切出，PR 合并后删除；未合并的实验分支保留在远端备查。

## 三、提交规范

中后期采用**约定式提交（Conventional Commits）**，格式为 `type(scope): 描述 (#PR)`，PR 标题与 squash 提交均带编号；Issue 追溯在 PR 描述中用 `Closes #编号` 关联（早期提交未统一使用 `Closes` 关键字，属已记录的改进项）。

截至 `1f110ee` 的 119 条非合并提交前缀分布：

| 前缀 | 数量 | 说明 |
| --- | --- | --- |
| `docs` | 65 | 过程记录、设计文档、验收 / 部署证据、答辩材料 |
| 早期非规范（Update / Add / Implement 等） | 23 | 项目起步阶段，未统一前缀 |
| `fix` | 11 | 缺陷修复 |
| `feat` | 8 | 功能实现 |
| `ci` | 5 | 流水线、门禁、Sonar 与部署校验调整 |
| `test` | 5 | 单元 / 契约 / 集成测试补充 |
| `chore` | 2 | 工程配置与依赖 |

示例：

```text
feat(question): 支持为问题添加 1–5 个标签 (#12)
fix(vote): 修复重复投票导致票数错误 (#18)
test(reputation): 补充事件链路幂等与边界用例 (#33)
fix(contract): 显式登记契约生成目录，让 failsafe 真正跑契约用例 (#47)
docs(defense): D3 敏捷过程证据包 (#62)
```

## 四、成员贡献统计（表 19）

统计口径：提交数按 `git shortlog --no-merges` 并按同一邮箱归并（喻向鹏含 `baga1234-q`、`挖掘机`、`yxp` 三个提交名，邮箱均为 `2162495464@qq.com` / 其 noreply 地址）；合并 PR 数按 PR 作者统计；Review 数按 GitHub **Pull Request Review**（APPROVED / CHANGES_REQUESTED / COMMENTED）覆盖的不同 PR 去重；“有实质意见”指该评审含明确正文或行内评论（非空泛批准）。

| 成员 | GitHub 账号 | 角色 | 提交数（不含合并） | 合并 PR 数 | 参与 Review 的 PR 数 | 有实质意见的 Review 数 | 关闭 Issue 数 | 主要负责模块 / 目录 |
| --- | --- | --- | --- | --- | --- | --- | --- | --- |
| 喻向鹏 | `baga1234-q`（含本地账号「挖掘机」、`yxp`） | PO / 后端 | **53** | **34** | **11** | **11**（累计 6 次请求修改、6 次批准、2 次评论，含同一 PR 多轮复审） | **14** | 后端 `backend/`、前端 `frontend/`、评审与 `docs/` |
| 从俊伟 | `NDGWCH666` | 前端 | **25** | **5** | 0（主仓 PR Review） | 0 | **1** | 前端 `frontend/`、CI 截图自动化、`docs/` |
| 王陈焓 | `xh314159261` | SM + QA | **17** | **12** | **1**（#45 正式 APPROVED）；另在合并后以 QA 评论复核 **#54 / #55 / #56** 共 3 个 PR | **1**（#45）；另有 3 条带清单依据的 QA 评审意见 | 0（多由 PR `Closes` 自动关闭，关闭操作记在合并人） | 测试与 CI 门禁、`docs/`、`.github/`、`deploy/` 验收 |
| 何宏鑫 | `bozhi0709` | 后端（部署 / 监控） | **15** | **9** | 0（主仓 PR Review） | 0 | 0 | 后端 `backend/`、`deploy/`、监控与备份证据、`docs/` |
| 龙晨 | `long2005hawk` | 后端 | **9** | **6** | 0（主仓 PR Review） | 0 | 0 | 后端声誉 / Q&A、`docs/` |
| **合计** | — | — | **119** | **66** | 正式 Review 覆盖 12 个 PR（含王 #45） | — | **15** | — |

> 说明：
> 1. **Issue 关闭口径**：主仓当前关闭的 15 个 Issue 中，14 个由喻向鹏、1 个由从俊伟执行关闭；多数业务 Issue 通过 PR 描述的 `Closes #n` 在合并时自动关闭，`closed_by` 记为执行合并的成员，不等于该 Issue 的实现人。
> 2. **早期评审口径**：Sprint1–2 团队尚未形成在 GitHub 上提交正式 Review 的习惯，评审以线下走查和**评审文档**留痕，例如王陈焓的《S2 Q&A 代码评审报告》（提交 `91b934c`，归档 `docs/team/S2-QA评审.md`，关注点为越权校验、参数校验与缓存失效）。这部分不计入上表的 PR Review API 数字。
> 3. **合并后 QA 复核**：王陈焓在 #54 / #55 / #56 合并后按 `docs/team/review-checklist.md` v1.0 逐条补了 QA 评审评论（非阻塞），其中 #56 提出的备份口令外置等问题作为遗留项跟踪，未在该 PR 内宣称已修复（见第六节）。

### 王陈焓（SM+QA）代表性提交（可核验）

| 日期 | 提交 / PR | 关联 PR |
| --- | --- | --- |
| 2026-12-14 | docs(defense): D8 个人贡献声明定稿 + 签名 PDF | #81 |
| 2026-12-10 | docs(defense): D3 敏捷过程证据包 | #62 |
| 2026-12-10 | docs(lab8): QA 部署验收清单与 Sprint4 收口文档 | #57 |
| 2026-11-26 | fix(ci): 镜像构建带入 checkstyle 规则集配置 | #49 |
| 2026-11-26 | chore(quality): 接入 Checkstyle 门禁并落地评审清单 v1.0 | #46 |
| 2026-11-12 | test+docs: 声誉事件链路单测落地 + Retro/Planning 对齐 | #33 |
| 2026-10-26 | ci: 修正 failsafe/surefire 边界，解除占位模块对流水线阻断 | 分支提交 |
| 2026-10-26 | docs: S2 Q&A 代码评审报告（评审提交 `91b934c`） | 文档提交 |

## 五、可复现统计命令

在仓库根目录执行（PR / Review / Issue 也可用 GitHub REST API 或 `gh` CLI 获取）：

```bash
# 每人提交数（不含合并提交，按邮箱归并）
git shortlog -sne --no-merges main

# 已合并 PR 按作者统计
gh pr list --state merged --limit 500 \
  --json author --jq '.[].author.login' | sort | uniq -c

# 每个 PR 的正式 Review（评审人 / 状态 / 正文）
for n in $(gh pr list --state all --limit 500 --json number --jq '.[].number'); do
  gh api "repos/{owner}/{repo}/pulls/$n/reviews" \
    --jq '.[] | [.user.login,.state,(.body|length)] | @tsv'
done

# 关闭的 Issue（排除 PR）及关闭人
gh api 'repos/{owner}/{repo}/issues?state=closed&per_page=100' \
  --jq '[.[] | select(.pull_request|not)] | group_by(.closed_by.login)[] | {user:.[0].closed_by.login,count:length}'

# 按日期统计提交分布
git log --no-merges --date=short --pretty=format:'%ad' main | sort | uniq -c
```

## 六、Code Review 示例（表 20）

模板要求不少于 2 个“提出实质意见 → 作者修改 → 复审通过”的案例。以下两例均取自 PR 时间线，修改提交可在对应 PR 的 Commits 中核对。

### 案例 1：#50 SonarQube 质量门禁与前端 ESLint 接入（请求修改 → 8 个提交闭环 → 批准）

| 项 | 内容 |
| --- | --- |
| PR | [#50](https://github.com/hbuas-se-2026fall/cs2412-team06-campus-overflow/pull/50) `chore(ci)`：接入 SonarQube 质量门禁并将前端 ESLint 纳入 CI |
| 作者 | 从俊伟 `NDGWCH666` |
| 评审人 | 喻向鹏 `baga1234-q`（PO） |
| 首轮评审结论 | **CHANGES_REQUESTED**，给出 4 个可复现的阻塞点：**B1** 临时 Sonar 容器无令牌，扫描 job 报 `401 Unauthorized`；**B2** 未配置 `sonar.qualitygate.wait` 且门禁无覆盖率条件，截图中 `Coverage 0.0%` 仍 `Passed`，门禁不拦截；**B3** 根目录 `sonar-project.properties` 未被 `mvn -f backend/pom.xml` 扫描读取，项目名退化为 Maven 坐标；**B4** `0.0%` 覆盖率的 Dashboard 截图不能作为 Lab7 证据，要求重截真实导入后的看板 |
| 作者的修改 | 从俊伟在同一分支连续提交 8 个提交逐项闭环：CI 内用管理员账号就地生成 Sonar token；加 `qualitygate.wait=true` 并改为基线 + 增量两次扫描、门禁判新增代码；新增 `backend/sonar-project.properties` 并通过 `-Dproject.settings` 显式指定；用 Playwright 自动登录并抓取 Overall Code 看板（处理首次强制改密、页签切换）。覆盖率由 0% 修正到 **38.9%（Overall）**，run #107 三个 job 全绿 |
| 修改提交 | `a0e6aeb2` → `d71f2eba` → `86bd6c75` → `1fe90982` → `31bb03f3` → `570e6b37` → `5077e3ba` → `4ead7cb3`；PR squash 合并提交 `3d267351`。复审 APPROVED 评论见 PR #50（2026-12-03） |

### 案例 2：#28 Postman 全链路结果文档（事实性错误 → 按评审逐条修正 → 合并）

| 项 | 内容 |
| --- | --- |
| PR | [#28](https://github.com/hbuas-se-2026fall/cs2412-team06-campus-overflow/pull/28) `docs(postman)`：T5 全链路运行结果与 collection 补全 |
| 作者 | 何宏鑫 `bozhi0709` |
| 评审人 | 喻向鹏 `baga1234-q`（PO） |
| 首轮评审结论 | **CHANGES_REQUESTED**，指出 2 处事实错误与 3 处口径问题：① 声誉构成写错（写成投票 +1，实际 `UPVOTE=10`、`ACCEPTED=15`，25 = 10+15）；② “采纳后已采纳标志立即刷新（BUG#2）”缺少采纳后再次查询列表的步骤，结论无证据；③ 问题 id 在 PR 正文（id=5）与文档（id=4）不一致；④ 环境版本（MySQL 8.4 / Redis 7）与仓库口径（8.0.46 / 5.0.14.1）不符，需标注为个人环境；⑤ DoD 要求的截图 / 问题清单需注明去向或写 N/A |
| 作者的修改 | 提交 `464ea26c`“按 review 修正声誉构成 / 删 BUG#2 无证据句 / 统一 id 说明 / 注明个人环境”，逐条对应评审意见后合并 |
| 修改提交 | `464ea26c`；PR squash 合并提交 `2cb7f6a9`。见 PR #28 |

### 其他评审活动与遗留跟踪（如实记录）

- **#45**（龙晨 `long2005hawk` 补 reputation domain / application 测试）：王陈焓核对边界用例与声誉账本副作用断言后 **APPROVED**，未要求返工，属“批准 + 说明核对点”型评审。
- **#54 / #55 / #56 合并后 QA 复核**：王陈焓按评审清单 v1.0 以 PR 评论形式补做事后 QA。以 [#56](https://github.com/hbuas-se-2026fall/cs2412-team06-campus-overflow/pull/56)（备份脚本，作者何宏鑫，合并提交 `0de8c98`）为例，评审指出备份口令经 `sh -c "... -p'$DB_PASSWORD'"` 拼进容器命令行、同容器 `ps` 可见，建议改用 `MYSQL_PWD` 或 `--defaults-extra-file` 外置，并补 shellcheck 与备份 / 恢复断言。**当前实际状态**：脚本已改为从 `deploy/.env` 的 `DB_PASSWORD` 读取、未在仓库写死口令，但命令行 `-p` 外置、shellcheck、备份恢复断言接入 CI **尚未落实**，已在 D8 个人声明与遗留清单中跟踪，不在本报告表述为“已修复”。
- 早期 Sprint2 文档式评审见 `docs/team/S2-QA评审.md`（提交 `91b934c`）。

## 七、提交时间分布

`git log --no-merges` 按日期统计（截至 `1f110ee`）：

| 日期 | 提交数 | 大致阶段 |
| --- | --- | --- |
| 2026-10-22 | 16 | Sprint 1 / 起步 |
| 2026-10-26 | 8 | Sprint 1 收尾、CI 门禁 |
| 2026-10-28 | 17 | Sprint 2 |
| 2026-11-03 | 1 | Sprint 2 |
| 2026-11-04 | 3 | Sprint 2 |
| 2026-11-05 | 9 | Sprint 2 / 前端骨架与评审 |
| 2026-11-11 | 14 | Sprint 3 |
| 2026-11-12 | 8 | Sprint 3 |
| 2026-11-19 | 4 | Sprint 3 |
| 2026-11-26 | 4 | Sprint 4（质量门禁 / 契约测试 / 评审） |
| 2026-12-03 | 4 | Sprint 4（Sonar / 部署 / 监控） |
| 2026-12-09 | 3 | Lab8 收口与部署证据 |
| 2026-12-10 | 27 | 答辩材料 D1–D8 集中整理（squash 合入） |
| 2026-12-14 | 1 | D8 定稿签名（#81） |

- **代码与测试提交**分布在 2026-10-22 至 12-03 的四个 Sprint 内，每个 Sprint 均有提交、PR 与评审 / 合并记录，非期末集中突击；12-09 之后的高峰主要是答辩文档与部署证据整理。

GitHub Insights 截图（2026-12-14 截取，上图为 Contributors 每周提交与成员贡献，下图为 Commit activity 按周提交数）：

![Insights Contributors 贡献者与提交时间线](D5-insights-contributors.png)

![Insights Commit activity 按周提交活动](D5-insights-activity.png)

> 口径说明：Insights 网页显示的成员提交数为 54 / 22 / 17 / 15 / 10，与表 19 本地 `git shortlog --no-merges` 按邮箱归并的 53 / 25 / 17 / 15 / 9 存在 1–3 个差异，源于网页统计的时间窗口、是否计入合并提交以及 GitHub 账号与提交邮箱的关联方式不同。表 19 以可复现的本地 `git` 命令为准，截图作为 GitHub 网页侧的直观佐证。

## 八、协作问题复盘

**案例：早期个人 fork 与上游 main 分叉导致的合并对齐**

- **现象**：项目起步阶段部分成员从个人 fork（`baga1234-q/team-project`）提 PR，历史中出现多条 `Merge branch 'main' of https://github.com/baga1234-q/team-project`，即个人分支与上游主仓分叉后再合并。
- **原因**：fork 模式下各自本地基于旧基线开发，未频繁同步上游 main，合并时双方已有不同提交，产生分叉需要手动对齐。
- **解决过程**：合并时将个人分支改动与上游 main 逐条对齐后合入；中期起把开发统一迁到团队主仓的短生命周期 `feature/` 分支，废弃 fork 提交流程，并在 PR 前 rebase 最新 main。
- **预防措施**：
  1. 所有功能在主仓分支开发，PR 前先同步 / rebase `main`；
  2. PR 须经 CI（后端 / 前端 / Sonar）通过并至少一人评审后再 squash 合并；
  3. 分支按 `type/topic` 命名，合入后删除，避免长期悬挂分支。

> 另一个典型集成失败是 #47 的“CI 显示绿色但契约测试实际执行 0 条”：failsafe 的 include 模式未匹配生成的测试类，且 `Tests run: 0` 在 Maven 中仍算成功。通过显式登记 `target/generated-test-sources` 为测试源码根并收敛 include 模式修复（详见第六节案例 1）。这促使团队把“核对测试报告里的真实用例数”纳入评审清单。

## 九、提交物自检与待补清单

- [x] 每人提交数 / 合并 PR 数 / Review 数 / 关闭 Issue 数（2026-12-14 GitHub API + git 统计，见表 19）
- [x] 表 20 两个“请求修改 → 作者修改 → 复审通过”案例（#50、#28），附修改与合并提交
- [x] 复核 `v1.0-final` 标签：指向 `a55e67b`，标签后仅答辩文档，不移动代码标签
- [x] **Insights 截图**：`D5-insights-contributors.png`、`D5-insights-activity.png` 已截取并嵌入第七节
- [ ] **分支保护规则截图（受限项）**：学生账号访问 Settings → Branches 返回 404，需课程 Owner / 教师提供 `D5-branch-protection.png`；无法取得时以 PR 评审与 CI 检查记录佐证
- [ ] 若教学平台要求 PDF：将本 md（含截图）导出为 `D5-Git协作报告.pdf` 后上传（模板允许 Markdown 或 PDF）
