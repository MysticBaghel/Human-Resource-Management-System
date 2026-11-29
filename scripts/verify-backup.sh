#!/usr/bin/env bash
set -euo pipefail

cd "$(dirname "${BASH_SOURCE[0]}")/.."

COMPOSE=(docker compose -f compose.yaml -f compose.prod.yaml)

BACKUP_FILE="${1:-$(find backups -maxdepth 1 -name 'hrms_*.dump' -type f | sort | tail -1)}"
RESTORE_DB="hrms_restore_$(date +%s)_$$"

if [[ ! -f "$BACKUP_FILE" ]]; then
    echo "[ERROR] Backup file not found."
    exit 1
fi

cleanup() {
    "${COMPOSE[@]}" exec -T db \
        dropdb -U hrms --if-exists "$RESTORE_DB"
}

echo "[INFO] Verifying: $BACKUP_FILE"

"${COMPOSE[@]}" exec -T db \
    createdb -U hrms "$RESTORE_DB"

trap cleanup EXIT

echo "[INFO] Restoring into temporary database..."

"${COMPOSE[@]}" exec -T db \
    pg_restore -U hrms -d "$RESTORE_DB" \
    --exit-on-error < "$BACKUP_FILE"

echo "[INFO] Restored user count:"

"${COMPOSE[@]}" exec -T db \
    psql -U hrms -d "$RESTORE_DB" \
    -v ON_ERROR_STOP=1 \
    -c "SELECT COUNT(*) FROM accounts_user;"

echo "[SUCCESS] Recovery verification passed."