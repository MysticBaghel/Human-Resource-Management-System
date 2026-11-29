#!/usr/bin/env bash
set -euo pipefail

cd "$(dirname "${BASH_SOURCE[0]}")/.."

COMPOSE=(docker compose -f compose.yaml -f compose.prod.yaml)

BACKUP_DIR="backups"
BACKUP_FILE="$BACKUP_DIR/hrms_$(date +%Y%m%d_%H%M%S).dump"

umask 077
mkdir -p "$BACKUP_DIR"
chmod 700 "$BACKUP_DIR"

echo "[INFO] Creating PostgreSQL backup..."

if "${COMPOSE[@]}" exec -T db \
    pg_dump -U hrms -d hrms -Fc > "${BACKUP_FILE}.tmp"; then

    mv "${BACKUP_FILE}.tmp" "$BACKUP_FILE"
else
    rm -f "${BACKUP_FILE}.tmp"
    echo "[ERROR] Backup failed."
    exit 1
fi

echo "[INFO] Verifying backup archive..."

"${COMPOSE[@]}" exec -T db \
    pg_restore --list < "$BACKUP_FILE" > /dev/null

echo "[SUCCESS] Backup created: $BACKUP_FILE"
echo "[INFO] Size: $(du -h "$BACKUP_FILE" | cut -f1)"