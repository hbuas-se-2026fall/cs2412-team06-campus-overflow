# Lab8 前端镜像：多阶段（node 构建 -> nginx 运行时）
# 用 npm ci 保证与 lockfile 一致（比 npm install 可复现），--ignore-scripts 跳过 husky（容器内没有 git 钩子需求）
FROM node:20-alpine AS build
WORKDIR /src
COPY frontend/package.json frontend/package-lock.json ./
RUN npm ci --ignore-scripts --no-audit --no-fund
COPY frontend/ ./
RUN npm run build

FROM nginx:1.27-alpine
COPY deploy/nginx.conf /etc/nginx/conf.d/default.conf
COPY --from=build /src/dist /usr/share/nginx/html
EXPOSE 80
