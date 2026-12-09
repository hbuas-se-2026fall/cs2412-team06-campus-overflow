# 数据库备份与定时任务

## 组成

| 文件 | 说明 |
| --- | --- |
| `backup.sh` | 备份脚本：`mysqldump` 导出后 gzip 压缩，按保留天数清理过期备份 |
| `crontab.txt` | 每日 03:00 执行备份的 cron 配置 |

## 环境变量（deploy/.env）

脚本从 `deploy/.env` 读取 `DB_PASSWORD`；数据库名/账号/容器名可用环境变量覆盖，见 `backup.sh` 头部注释。

## 安装（服务器）

```bash
# 1. 赋予执行权限
chmod +x deploy/backup/backup.sh

# 2. 手动跑一次验证备份能生成
sudo BACKUP_DIR=/opt/backup deploy/backup/backup.sh
ls -lh /opt/backup

# 3. 安装定时任务（路径按实际部署目录调整）
crontab deploy/backup/crontab.txt
# 或 crontab -e 粘贴 crontab.txt 中的 0 3 * * * 一行
```

## 恢复

```bash
# 用最近一次备份导回（在服务器上）
gunzip -c /opt/backup/campus_overflow_YYYY-MM-DD.sql.gz \
  | docker exec -i co-mysql sh -c "exec mysql -ucampus -p\"$DB_PASSWORD\" campus_overflow"
```

## 保留策略

- 默认保留 14 天备份，可用 `BACKUP_RETENTION_DAYS` 调整。
- Redis 只存会话与排行榜，不做备份。
