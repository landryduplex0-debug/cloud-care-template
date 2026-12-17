#!/usr/bin/env bash
# Daily database backup: keeps 7 daily + 4 weekly copies, optional off-site copy via rclone.
set -euo pipefail
cd "$(dirname "$0")/.."
set -a; source .env; set +a

BACKUP_DIR="${BACKUP_DIR:-./backups}"
mkdir -p "$BACKUP_DIR/daily" "$BACKUP_DIR/weekly"
stamp="$(date +%F_%H%M)"
tmp="$BACKUP_DIR/daily/db_$stamp.sql.gz.tmp"
out="$BACKUP_DIR/daily/db_$stamp.sql.gz"
trap 'rm -f "$tmp"' EXIT

docker compose exec -T db pg_dump -U "$POSTGRES_USER" --clean --if-exists --no-owner "$POSTGRES_DB" | gzip > "$tmp"
gzip -t "$tmp"                       # refuse a corrupt archive
[ -s "$tmp" ] || { echo "empty backup" >&2; exit 1; }
mv "$tmp" "$out"

# Sunday = weekly copy
if [ "$(date +%u)" = "7" ]; then cp "$out" "$BACKUP_DIR/weekly/"; fi

# Retention
{ ls -1t "$BACKUP_DIR"/daily/*.gz 2>/dev/null || true; } | tail -n +8 | xargs -r rm -f
{ ls -1t "$BACKUP_DIR"/weekly/*.gz 2>/dev/null || true; } | tail -n +5 | xargs -r rm -f

# Off-site copy (recommended: a backup on the same server is not enough)
if [ -n "${RCLONE_REMOTE:-}" ]; then
  rclone copy "$BACKUP_DIR" "$RCLONE_REMOTE"
fi
echo "backup ok: $out"
