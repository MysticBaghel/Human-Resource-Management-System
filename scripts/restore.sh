#!/usr/bin/env bash
set -euo pipefail

cd "$(dirname "${BASH_SOURCE[0]}")/.."

COMPOSE=(docker compose -p hrms-prod -f compose.yaml -f compose.prod.yaml --profile production)

BACKUP_FILE="${1:-}"

if [[ -z "$BACKUP_FILE" || ! -f "$BACKUP_FILE" ]]; then
    echo "Usage: $0 backups/hrms_example.dump"
    exit 1
fi

echo "[INFO] Validating backup archive..."

"${COMPOSE[@]}" exec -T db \
    pg_restore --list < "$BACKUP_FILE" > /dev/null

echo "[WARNING] Target: hrms-prod database"
echo "[WARNING] Existing database data will be replaced."
echo "[INFO] Backup: $BACKUP_FILE"

read -r -p "Type RESTORE to continue: " CONFIRM

if [[ "$CONFIRM" != "RESTORE" ]]; then
    echo "[INFO] Restore cancelled."
    exit 0
fi

echo "[INFO] Testing backup recovery..."
./scripts/verify-backup.sh "$BACKUP_FILE"

echo "[INFO] Creating safety backup..."
./scripts/backup.sh

echo "[INFO] Stopping application..."
"${COMPOSE[@]}" stop frontend-prod backend

echo "[INFO] Restoring production database..."

"${COMPOSE[@]}" exec -T db \
    pg_restore -U hrms -d hrms \
    --clean --if-exists --single-transaction \
    --exit-on-error < "$BACKUP_FILE"

echo "[INFO] Starting application..."
"${COMPOSE[@]}" up -d --wait frontend-prod

echo "[SUCCESS] Database restoration completed."