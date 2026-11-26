#!/bin/bash
# ==============================================================================
# Automated Disaster Failover Orchestration Script
# Student: Omm | Roll No: 2301730333
# ==============================================================================
set -euo pipefail

PRIMARY_SERVICE="recovery-db"
STANDBY_SERVICE="recovery-db-standby"
NAMESPACE="default"
HEALTH_CHECK_TIMEOUT=5

echo "[$(date '+%Y-%m-%d %H:%M:%S')] Monitoring Primary Database health: ${PRIMARY_SERVICE}..."

# Health check primary
if ! nc -z -w "${HEALTH_CHECK_TIMEOUT}" "${PRIMARY_SERVICE}" 5432; then
  echo "[ALERT] [$(date '+%Y-%m-%d %H:%M:%S')] Primary DB (${PRIMARY_SERVICE}) unreachable! Initiating automated failover..."
  
  # Step 1: Promote Standby DB to Primary
  echo "[FAILOVER] Promoting standby replica to read-write mode..."
  kubectl exec -n "${NAMESPACE}" deployment/recovery-db-standby -- su - postgres -c "pg_ctl promote -D /var/lib/postgresql/data" || true
  
  # Step 2: Reroute Service Endpoint
  echo "[FAILOVER] Updating Kubernetes service selector to point to Standby..."
  kubectl patch service "${PRIMARY_SERVICE}" -n "${NAMESPACE}" -p '{"spec":{"selector":{"app":"recovery-db-standby"}}}'
  
  # Step 3: Verify Traffic Recovery
  sleep 3
  if nc -z -w "${HEALTH_CHECK_TIMEOUT}" "${PRIMARY_SERVICE}" 5432; then
    echo "[SUCCESS] [$(date '+%Y-%m-%d %H:%M:%S')] Failover successfully completed. Traffic routed to Standby instance."
  else
    echo "[ERROR] Standby health check failed!"
    exit 1
  fi
else
  echo "[STATUS] Primary database is healthy and responding on port 5432."
fi
