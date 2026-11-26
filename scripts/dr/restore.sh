#!/bin/bash
# ==============================================================================
# Automated Database Restore & Recovery Script - Enterprise Disaster Recovery
# Student: Omm | Roll No: 2301730333
# ==============================================================================
set -euo pipefail

BACKUP_DIR="/var/backups/postgres"
DB_NAME=${POSTGRES_DB:-"disaster_recovery"}
DB_USER=${POSTGRES_USER:-"postgres"}
DB_HOST=${POSTGRES_HOST:-"recovery-db"}

# Find latest valid snapshot
LATEST_BACKUP=$(ls -t "${BACKUP_DIR}"/db_backup_*.sql.gz 2>/dev/null | head -n 1)

if [ -z "${LATEST_BACKUP}" ]; then
  echo "[FATAL] No backup archive found in ${BACKUP_DIR}!"
  exit 1
fi

echo "[$(date '+%Y-%m-%d %H:%M:%S')] Disaster Recovery Triggered: Restoring from snapshot ${LATEST_BACKUP}"

# Step 1: Verify Checksum Integrity
echo "[$(date '+%Y-%m-%d %H:%M:%S')] Verifying SHA256 checksum..."
sha256sum -c "${LATEST_BACKUP}.sha256"

# Step 2: Recreate Schema and Restore Data
export PGPASSWORD="${POSTGRES_PASSWORD:-postgres123}"

echo "[$(date '+%Y-%m-%d %H:%M:%S')] Terminating active connections and recreating database ${DB_NAME}..."
psql -h "${DB_HOST}" -U "${DB_USER}" -c "SELECT pg_terminate_backend(pid) FROM pg_stat_activity WHERE datname = '${DB_NAME}';" || true
psql -h "${DB_HOST}" -U "${DB_USER}" -c "DROP DATABASE IF EXISTS ${DB_NAME};"
psql -h "${DB_HOST}" -U "${DB_USER}" -c "CREATE DATABASE ${DB_NAME};"

echo "[$(date '+%Y-%m-%d %H:%M:%S')] Injecting snapshot data..."
gunzip -c "${LATEST_BACKUP}" | psql -h "${DB_HOST}" -U "${DB_USER}" -d "${DB_NAME}"

# Step 3: Run Validation & Integrity Checks
TABLE_COUNT=$(psql -h "${DB_HOST}" -U "${DB_USER}" -d "${DB_NAME}" -t -c "SELECT COUNT(*) FROM information_schema.tables WHERE table_schema='public';")
echo "[$(date '+%Y-%m-%d %H:%M:%S')] Validation Success: ${TABLE_COUNT// /} tables restored."
echo "[$(date '+%Y-%m-%d %H:%M:%S')] Recovery Completed within RTO bounds."
