# D3 敏捷过程证据包（Sprint 1 – Sprint 4）

> 对应答辩材料 **D3 敏捷过程证据包**（模板 C）。用于证明团队按 Scrum 迭代开发，而非期末集中突击；教师可对照 Issue 关闭时间与代码提交时间核验真实性。
> 维护人：SM 王（xh314159261）｜ 仓库：`hbuas-se-2026fall/cs2412-team06-campus-overflow`

## 一、目录与对应模板

| 文件 | 模板章节 | 内容 |
| --- | --- | --- |
| `product-backlog.md` | C1 产品待办列表 | US-001 ~ US-012：用户故事、GWT 验收标准、MoSCoW 优先级、所属 Sprint、状态、负责人、关联 Issue/PR |
| `sprint-1.md` | C2 Sprint 记录 | Sprint 1 需求与设计：基本信息、计划会待办、评审/回顾、出勤 |
| `sprint-2.md` | C2 Sprint 记录 | Sprint 2 前后端工程骨架：基本信息、计划会待办、评审/回顾、出勤 |
| `sprint-3.md` | C2 Sprint 记录 | Sprint 3 核心功能收口与测试质量门禁：基本信息、计划会待办、燃尽、评审/回顾、出勤 |
| `sprint-4.md` | C2 Sprint 记录 | Sprint 4 CI/CD 与部署上线：基本信息、计划会待办、评审/回顾、出勤 |
| `standups.md` | C3 站会记录 | 站会日期、成员、完成/计划/阻碍 |
| `burndown/` | C2 燃尽图 | 各 Sprint 燃尽数据与截图占位 |

## 二、口径说明（评审前必读）

1. **角色**：PO 喻向鹏（baga1234-q）；SM + QA 王（xh314159261）；后端 1 龙（long2005hawk）；后端 2 何（bozhi0709）；前端 从（NDGWCH666）。角色全程未轮值，按章程 v1.0 固定分工。
2. **故事点**：本团队未采用斐波那契故事点现场估点，工作量以任务卡（Issue）与合并 PR 计数；`product-backlog.md` 故事点列记为「未估点」。如评审要求补齐估点，需在 Sprint Planning 会现场校准后回填。
3. **Sprint 划分**：按章程第 9 节（Sprint 0 组建工具链 → Sprint 1 需求设计 → Sprint 2 工程骨架 → Sprint 3 核心功能与质量门禁 → Sprint 4 部署上线）。Sprint 0 仅团队组建与工具链搭建，不单列 Sprint 记录，证据见 Lab1 自我介绍 PR 与章程。
4. **状态口径**：✅ 已完成并入 main ｜ 🟡 部分完成 ｜ ⚠️ 待线上环境验证 ｜ ⛔ 未完成。
5. **可追溯证据**：PR 描述用 `Closes #编号` 关联 Issue；用户故事、代码与测试的追溯关系见各 Sprint 记录的「关联 PR/Issue」列。

## 三、待回填项（阻塞于证据导出，非漏做）

| 项 | 现状 | 回填动作 |
| --- | --- | --- |
| 燃尽图截图 | 仅有任务卡计数表，未取 GitHub Projects Insights 截图 | 答辩前从看板 Insights 导出带日期截图，放入 `burndown/` |
| 站会记录 | 站会在实验课与微信群进行，原始发言未导出成档 | 从微信群/课堂记录导出，按 `standups.md` 表 11 格式回填日期与三句话 |
| Sprint 1/2/4 出勤表 | 仅 Sprint 3 回顾纪要记 5 人全勤（2026-11-12） | 其余 Sprint 出勤按实际会议记录补填 |
| Sprint 4 回顾投票 | `docs/retro/sprint-4.md` 第四节行动项票选待 Review 现场会后回填 | 现场会后同步到 `sprint-4.md` |
