# D4 覆盖率归档（JaCoCo HTML 报告）

> 对应模板 D「附覆盖率 HTML 报告」。JaCoCo HTML 报告当前归档在 `docs/lab7/jacoco-report/`，本目录为 D4 索引入口，避免重复归档同一批 HTML。

## 模块覆盖率（与 `../D4-测试报告.md` 表 13 一致）

| 模块 | 行覆盖率 | 分支覆盖率 | 指令覆盖率 | HTML 入口 |
| --- | --- | --- | --- | --- |
| co-identity-domain | 75.7% | 60.6% | 78.2% | `../../lab7/jacoco-report/co-identity-domain/index.html` |
| co-qa-domain | 81.2% | 73.0% | 81.4% | `../../lab7/jacoco-report/co-qa-domain/index.html` |
| co-qa-application | 100.0% | 75.9% | 98.0% | `../../lab7/jacoco-report/co-qa-application/index.html` |
| co-reputation-domain | 96.2% | 94.8% | 97.4% | `../../lab7/jacoco-report/co-reputation-domain/index.html` |
| co-reputation-application | 93.2% | 91.7% | 89.4% | `../../lab7/jacoco-report/co-reputation-application/index.html` |
| co-discovery-domain | 81.0% | 73.9% | 75.3% | `../../lab7/jacoco-report/co-discovery-domain/index.html` |
| co-shared-kernel | 98.3% | 90.6% | 99.4% | `../../lab7/jacoco-report/co-shared-kernel/index.html` |
| **七模块合计** | **90.1%** | **77.9%** | **90.0%** | `../../lab7/jacoco-report/index.html` |

## 口径备注

- 上表为已导出 CSV / HTML 的 7 个有测试模块；`interfaces` / `infrastructure` / `co-bootstrap` 等无单测模块未纳入。
- 全量 27 模块口径：行覆盖约 58.9%、指令覆盖 77.1%；Sonar 整体 Coverage 38.9%，见 `docs/lab7/sonar-dashboard.png`。
- 覆盖率只统计团队新增代码；教师初始版本代码按包排除。

## 定稿动作

- [ ] 若评审要求 D4-coverage 自包含：将 `docs/lab7/jacoco-report/` 整目录复制到本目录，并把上表相对路径改为本目录内路径。
