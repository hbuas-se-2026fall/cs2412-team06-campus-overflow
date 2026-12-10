# Lab8 上线前后端验收（从 · 前端）

> 对应 Lab8 分工表「从（前端）」：上线后前端验证（深链 SPA fallback、静态资源 404、/api 同源携带 Cookie、移动端首页）+ 核查 `deploy/nginx.conf` 安全头是否生效。
> 本文与同目录截图为本行交付物；后端指标告警（龙）、故障演练（王）、部署备份（何）不在本文件范围。

## 一、验收环境与口径

| 类别 | 说明 |
| --- | --- |
| 静态核对 | 基于 main `6e13c27` 的部署配置与前端源码逐条核对 |
| 本地构建 | 本机复现 CI frontend job 同套命令（typecheck / lint / build），结果见第四节 |
| 运行态实测 | 本机用便携 MySQL 8.0.29 / Redis 5.0.14.1 / Nginx 1.29.8 + 后端 fat jar（JDK21）起联调环境验证。Nginx `root` 指向前端 `dist`，`/api/` 反代本机后端 `localhost:8080`（仓库 compose 中为 `backend:8080`），安全头配置与仓库 `deploy/nginx.conf` 一致；结论反映前端链路与 Nginx 行为，不等同线上服务器实测 |

## 二、静态核对结论

| 编号 | 验收项 | 配置 / 代码位置 | 静态结论 |
| --- | --- | --- | --- |
| F1 | 深链 SPA fallback | `deploy/nginx.conf` `location / { try_files $uri $uri/ /index.html; }`；`frontend/src/App.tsx` BrowserRouter 六条路由（`/`、`/questions/:id`、`/ask`、`/login`、`/leaderboard`、`/notifications`） | 配置与路由齐备：深链刷新由 Nginx 回退 `index.html`，再交前端路由接管 |
| F2 | 静态资源 404 | `deploy/nginx.conf` 同一条 `try_files` | 当前配置对未命中路径统一回退 `/index.html`（200），缺失的带哈希 js/css 也会回退，不返回 Nginx 404。这是 SPA fallback 的通用取舍；实际行为见第三节实测 |
| F3 | /api 同源携带 Cookie | Nginx `location /api/ { proxy_pass http://backend:8080; }` 同源反代；`frontend/src/api.ts` fetch `credentials: 'include'`、`frontend/src/api/client.ts` `withCredentials: true`，baseURL 为相对路径 `/api/v1`；后端 `SESSION` Cookie `http-only: true`、`same-site: lax`（prod 下 `secure: true`），`XSRF-TOKEN` 走双提交 | 同源 Cookie 链路在配置与代码层闭环；运行态携带情况见第三节实测 |
| F4 | 移动端首页 | `frontend/dist/index.html` 含 `viewport` meta；`frontend/src/styles.css` `@media (max-width: 860px)` 两栏降级为单列 | 基础响应式已具备；窄视口实际排版见第三节实测 |
| F5 | Nginx 安全头 | `deploy/nginx.conf` L10-12：`X-Content-Type-Options nosniff`、`X-Frame-Options DENY`、`Referrer-Policy strict-origin-when-cross-origin` | 三个头在 server 块声明，`location /` 与 `location /api/` 响应均继承；实测下发情况见第三节 |

### 安全头缺口（记录，不在本行擅自改）

- **Content-Security-Policy**：后端对 `/api` 响应下发了 CSP（`default-src 'self'; img-src 'self' https: data:; style-src 'self' 'unsafe-inline'; script-src 'self'; frame-ancestors 'none'`）；Nginx 静态资源响应未单独配置 CSP。前端使用 antd 与内联样式，静态层启用 CSP 需逐条评估白名单，留作后续加固项。
- **Strict-Transport-Security**：当前监听 HTTP 80，不上 HSTS 属合理；切到 HTTPS 后再补 `Strict-Transport-Security`。

## 三、运行态实测记录（2026-12-09，本机联调环境）

| 编号 | 验证点 | 实测结果 | 判定 | 证据 |
| --- | --- | --- | --- | --- |
| F1 | 深链 SPA fallback | `GET /questions/1` → 200，`Content-Type: text/html`，响应体为 `index.html`；浏览器直接访问 `/questions/1` 后 URL 保持不变，前端路由渲染「问题不存在」空态，无白屏、无 Nginx 404 | 通过 | `screenshots/spa-deep-link.png` |
| F2 | 静态资源 404 | 不存在的 `/assets/nonexistent-abc123.js` → 200 `text/html`（回退 `index.html`，430 字节），`.css` 行为相同；真实 `/assets/index-CGmF_UTt.js` → 200 `application/javascript`。取舍：缺失带哈希资源回退 HTML 而非 404，浏览器会因 MIME 不符拒绝执行，属 SPA 通用取舍 | 符合预期（取舍已注明） | 本机报文留存 `lab8-env/probe/js.hdr`、`js.body` |
| F3 | /api 同源携带 Cookie | 浏览器 Network 中 `/api/v1/auth/csrf`、`/api/v1/tags/popular?limit=15`、`/api/v1/questions?page=1`、`/api/v1/auth/me` 全部同源 `http://localhost/api/...`，状态 ok，无 CORS 报错；注册测试账号 `lab8tester` → 201 `{"id":1}`，XSRF 双提交校验通过；登录 → 200，`Set-Cookie: SESSION=...; Path=/; HttpOnly; SameSite=Lax`，`XSRF-TOKEN` Cookie 保留；携带 SESSION 访问 `/api/v1/auth/me` → 200 返回用户视图，会话识别正常 | 通过 | 浏览器 Network；报文留存 `lab8-env/probe/login.hdr`、`me.hdr`、`cookies.txt` |
| F4 | 移动端首页 | 视口 570×839（低于 860px 断点），首页单列排布，顶部导航不溢出，搜索 / 排序 / 未回答筛选换行可读；`viewport` meta 已在 `index.html` | 通过 | `screenshots/mobile-home.png`、`screenshots/login-page.png`、`screenshots/leaderboard.png` |
| F5 | 安全头实测 | Nginx 静态首页响应头：`X-Content-Type-Options: nosniff`、`X-Frame-Options: DENY`、`Referrer-Policy: strict-origin-when-cross-origin` 均实际下发；`/api` 响应由后端叠加 CSP、`X-XSS-Protection: 0`、`Cache-Control: no-store`。三安全头在响应中后端与 Nginx 各出现一次（叠加，无冲突） | 通过（Nginx 三齐全；CSP 缺口见第二节） | 报文留存 `lab8-env/probe/index.hdr` |

### 实测补充说明

- 未登录访问 `/api/v1/auth/me` 返回 401（`AUTH-401`，「请先登录」）；登录携带 SESSION 后返回 200，鉴权与会话链路符合预期。
- dev profile 下 `SESSION` 不带 `Secure`（配置 `COOKIE_SECURE:false`），与 `application.yml` 一致；prod profile 下 `secure: true`。
- 库表由 Flyway 自动迁移建立（本机库 `campus_overflow`，20 张表）；测试账号仅用于本机联调，未写入团队仓库数据。
- 本机前后端均无种子数据，问题列表、排行榜、热门标签均为空态，前端空态文案与单列布局已正常渲染。

## 四、本地构建验证（2026-12-09）

本机复现 CI frontend job 同套命令，依赖 `npm ci` 安装 282 包成功：

| 检查 | 命令 | 结果 |
| --- | --- | --- |
| 类型检查 | `npm run typecheck`（`tsc --noEmit`） | 通过，exit 0 |
| 代码检查 | `npm run lint`（`eslint .`） | 通过，exit 0 |
| 生产构建 | `npm run build`（`tsc -b && vite build`） | 通过，exit 0；1566 模块，产物 `dist/index.html` + 带哈希 CSS/JS |

> 说明：CI 用 Node 20 跑同套命令；本机 Node v26.13.0 仅作本地复现，流水线以 CI 的 Node 20 结果为准。

## 五、边界与遗留

- 本文件只覆盖前端验收与 Nginx 静态配置 / 安全头核对，不改后端业务代码与测试。
- 本机联调环境用于验证前端链路与 Nginx 行为；课程测试服务器 / 线上域名到位后，建议在同一套用例下回归一次深链、同源 Cookie 与安全头，并补线上地址截图。
- Nginx 静态资源层 CSP、HTTP 转 HTTPS 后的 HSTS 为后续加固项，未在本行擅自改动配置。
