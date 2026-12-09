#!/usr/bin/env bash
#
# CampusOverflow 数据库备份脚本（服务器部署用）
# 由 cron 每日 03:00 调用（见 crontab.txt）。
# 从 deploy/.env 读取 DB_PASSWORD，不写死密码；备份产物 gzip 压缩，按保留天数清理。
#
# 可调环境变量：
#   BACKUP_DIR            备份目录（默认 /opt/backup）
#   BACKUP_RETENTION_DAYS 保留天数（默认 14）
#   DB_NAME               数据库名（默认 campus_overflow）
#   DB_USER               数据库账号（默认 campus）
#   CONTAINER             MySQL 容器名（默认 co-mysql）
set -euo pipefail

# ------------- 配置 -------------
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
DEPLOY_DIR="$(cd "$SCRIPT_DIR/.." && pwd)"
ENV_FILE="$DEPLOY_DIR/.env"

BACKUP_DIR="${BACKUP_DIR:-/opt/backup}"
BACKUP_RETENTION_DAYS="${BACKUP_RETENTION_DAYS:-14}"
DB_NAME="${DB_NAME:-campus_overflow}"
DB_USER="${DB_USER:-campus}"
CONTAINER="${CONTAINER:-co-mysql}"

mkdir -p "$BACKUP_DIR"
LOG_FILE="$BACKUP_DIR/backup.log"

log() {
    echo "[$(date '+%Y-%m-%d %H:%M:%S')] $*" | tee -a "$LOG_FILE"
}

# ------------- 读取数据库密码 -------------
if [[ ! -f "$ENV_FILE" ]]; then
    log "ERROR: 环境文件不存在：$ENV_FILE"
    exit 1
fi
# .env 为 KEY=VALUE 格式，导入为环境变量（不导出未设置的变量）
set -a
# shellcheck disable=SC1090
source "$ENV_FILE"
set +a

if [[ -z "${DB_PASSWORD:-}" ]]; then
    log "ERROR: $ENV_FILE 中未设置 DB_PASSWORD"
    exit 1
fi

# ------------- 执行备份 -------------
DATE="$(date '+%F')"
BACKUP_FILE="$BACKUP_DIR/${DB_NAME}_${DATE}.sql.gz"
START_TS="$(date '+%s')"

log "开始备份：容器=$CONTAINER 库=$DB_NAME -> $BACKUP_FILE"

# --single-transaction：InnoDB 一致性快照，不锁表；--routines/--triggers：保留存储过程与触发器
# --no-tablespaces：应用账号无 PROCESS 权限，跳过表空间信息导出，避免权限告警
if ! docker exec "$CONTAINER" sh -c \
    "exec mysqldump -u'$DB_USER' -p'$DB_PASSWORD' --single-transaction --routines --triggers --no-tablespaces '$DB_NAME'" \
    | gzip > "$BACKUP_FILE"; then
    log "ERROR: mysqldump 失败，备份未生成"
    exit 1
fi

SIZE="$(du -h "$BACKUP_FILE" | cut -f1)"
ELAPSED="$(( $(date '+%s') - START_TS ))"
log "备份完成：$BACKUP_FILE（$SIZE，耗时 ${ELAPSED}s）"

# ------------- 清理过期备份 -------------
DELETED="$(find "$BACKUP_DIR" -maxdepth 1 -name "${DB_NAME}_*.sql.gz" -mtime "+${BACKUP_RETENTION_DAYS}" -print -delete | wc -l)"
log "清理 ${BACKUP_RETENTION_DAYS} 天前的备份：删除 ${DELETED} 个文件"

log "备份任务结束"
