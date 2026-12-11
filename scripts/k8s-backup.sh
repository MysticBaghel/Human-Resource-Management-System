#!/usr/bin/env bash
set -euo pipefail
umask 077

BACKUP_DIR="$HOME/hrms-backups"
mkdir -p "$BACKUP_DIR"
chmod 700 "$BACKUP_DIR"

BACKUP="$BACKUP_DIR/hrms-k8s-$(date +%F-%H%M%S).dump"
TEMP=$(mktemp "$BACKUP_DIR/.backup-XXXXXX")

trap 'rm -f "$TEMP"' EXIT

kubectl --context=hrms-prod -n hrms-prod \
    exec postgres-0 -- \
    pg_dump -U hrms -d hrms -Fc > "$TEMP"

test -s "$TEMP"

kubectl --context=hrms-prod -n hrms-prod \
    exec -i postgres-0 -- pg_restore -l < "$TEMP" > /dev/null

mv "$TEMP" "$BACKUP"

echo "Backup created and archive validated:"
ls -lh "$BACKUP"
