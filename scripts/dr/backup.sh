#!/bin/bash
# ==============================================================================
# Automated Database Backup Script - Enterprise Disaster Recovery
# Student: Omm | Roll No: 2301730333
# Target: PostgreSQL Database (recovery-db)
# ==============================================================================
set -euo pipefail

BACKUP_DIR="/var/backups/postgres"
TIMESTAMP=$(date +"%Y%m%d_%H%M%S")
BACKUP_FILE="${BACKUP_DIR}/db_backup_${TIMESTAMP}.sql.gz"
DB_NAME=${POSTGRES_DB:-"disaster_recovery"}
DB_USER=${POSTGRES_USER:-"postgres"}
DB_HOST=${POSTGRES_HOST:-"recovery-db"}

mkdir -p "${BACKUP_DIR}"

echo "[$(date '+%Y-%m-%d %H:%M:%S')] Starting automated database backup for: ${DB_NAME} on host: ${DB_HOST}..."

# Export compressed dump with SHA256 checksum verification
PGPASSWORD="${POSTGRES_PASSWORD:-postgres123}" pg_dump -h "${DB_HOST}" -U "${DB_USER}" -d "${DB_NAME}" | gzip > "${BACKUP_FILE}"

sha256sum "${BACKUP_FILE}" > "${BACKUP_FILE}.sha256"

BACKUP_SIZE=$(du -h "${BACKUP_FILE}" | cut -f1)
echo "[$(date '+%Y-%m-%d %H:%M:%S')] Backup successfully created: ${BACKUP_FILE} (${BACKUP_SIZE})"
echo "[$(date '+%Y-%m-%d %H:%M:%S')] Integrity checksum: $(cat "${BACKUP_FILE}.sha256" | cut -d' ' -f1)"

# Maintain rolling 7-day retention
find "${BACKUP_DIR}" -name "*.sql.gz" -mtime +7 -delete
echo "[$(date '+%Y-%m-%d %H:%M:%S')] Retention policy executed: Stored backups pruned."
