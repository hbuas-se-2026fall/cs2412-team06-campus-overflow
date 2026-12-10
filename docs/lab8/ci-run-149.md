# CI run #149 记录（main @ 0349946）

- 运行地址：https://github.com/hbuas-se-2026fall/cs2412-team06-campus-overflow/actions/runs/48458374837
- 触发：push，2026-12-10T02:40:32Z
- 结论：success，总时长 6 分 27 秒

| Job | 结论 | 耗时 | 链接 |
| --- | --- | --- | --- |
| 后端构建与验证 | success | 2 分 19 秒 | https://github.com/hbuas-se-2026fall/cs2412-team06-campus-overflow/actions/runs/48458374837/job/148852192302 |
| 前端构建 | success | 0 分 26 秒 | https://github.com/hbuas-se-2026fall/cs2412-team06-campus-overflow/actions/runs/48458374837/job/148852192779 |
| SonarQube 静态扫描 | success | 3 分 33 秒 | https://github.com/hbuas-se-2026fall/cs2412-team06-campus-overflow/actions/runs/48458374837/job/148853260318 |
| 一键启动与监控截图 | success | 4 分 2 秒 | https://github.com/hbuas-se-2026fall/cs2412-team06-campus-overflow/actions/runs/48458374837/job/148853260337 |
| 容器镜像构建与推送 | success | 1 分 37 秒 | https://github.com/hbuas-se-2026fall/cs2412-team06-campus-overflow/actions/runs/48458374837/job/148853260427 |
| 部署到测试环境 | skipped | — | https://github.com/hbuas-se-2026fall/cs2412-team06-campus-overflow/actions/runs/48458374837/job/148854019222 |

`部署到测试环境` 为 skipped：`if: vars.DEPLOY_HOST != ''`，课程测试服务器下发前 Variables/Secrets 为空，未配之前该 job 不会执行；无服务器时的部署演练由 `一键启动与监控截图`（compose-smoke）承担。

截图：`ci-run-149.png`（运行摘要 + 任务图）、`ci-run-149-graph.png`（缩放到 70% 后看全 6 个任务框）。
