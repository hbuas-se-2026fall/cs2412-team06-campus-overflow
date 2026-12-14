# D4 覆盖率归档（JaCoCo HTML 报告）

> 对应模板 D「附覆盖率 HTML 报告」。本目录为**自包含**的 JaCoCo 报告根目录，由 `docs/lab7/jacoco-report/` 复制归档，入口为 [`index.html`](index.html)，可直接用浏览器打开，或随 D4 文件夹一起提交/上传教学平台。

## 模块覆盖率（与 `../D4-测试报告.md` 表 13 一致）

| 模块 | 行覆盖率 | 分支覆盖率 | 指令覆盖率 | HTML 入口 |
| --- | --- | --- | --- | --- |
| co-identity-domain | 75.7% | 60.6% | 78.2% | [`co-identity-domain/index.html`](co-identity-domain/index.html) |
| co-qa-domain | 81.2% | 73.0% | 81.4% | [`co-qa-domain/index.html`](co-qa-domain/index.html) |
| co-qa-application | 100.0% | 75.9% | 98.0% | [`co-qa-application/index.html`](co-qa-application/index.html) |
| co-reputation-domain | 96.2% | 94.8% | 97.4% | [`co-reputation-domain/index.html`](co-reputation-domain/index.html) |
| co-reputation-application | 93.2% | 91.7% | 89.4% | [`co-reputation-application/index.html`](co-reputation-application/index.html) |
| co-discovery-domain | 81.0% | 73.9% | 75.3% | [`co-discovery-domain/index.html`](co-discovery-domain/index.html) |
| co-shared-kernel | 98.3% | 90.6% | 99.4% | [`co-shared-kernel/index.html`](co-shared-kernel/index.html) |
| **七模块合计** | **90.1%（1015/1127）** | **77.9%（332/426）** | **90.0%（5469/6076）** | [`index.html`](index.html) |

每个模块目录下同时保留 `jacoco.csv`、`jacoco.xml`，数字可由 CSV 重新汇总复核。

## 口径备注

- 上表为已导出 CSV / HTML 的 7 个团队核心模块；`interfaces` / `infrastructure` / `co-bootstrap` 等薄测试模块未纳入该合计。
- 全量 27 模块 Lab7 时点口径：行覆盖约 58.9%、指令覆盖约 77.1%；SonarQube 整体 Coverage 为 45.2%（质量门 Passed，截图 `../D4-sonar-dashboard.png`）。统计分母与是否全量导入不同，勿与七模块合计混用。
- JaCoCo 未配置字节码级排除规则；团队新增代码通过“核心模块明细 + Sonar 新增代码质量门（`new_coverage ≥ 70`）”体现。
- 四个领域模块在 `verify` 阶段有 `jacoco:check` 行覆盖率门禁（阈值 0.70）。

## 归档说明

- [x] 已将 `docs/lab7/jacoco-report/` 整目录复制到本目录，D4 文件夹可脱离 `docs/lab7` 独立打开。
- [x] 模块数字与 `jacoco.csv`、D4 报告表 13 核对一致。
- [ ] 若答辩前在 JDK 21 + Docker 环境重新执行全量 `mvn verify`，可用新生成的 `backend/**/target/site/jacoco/` 覆盖本目录并更新数字。
