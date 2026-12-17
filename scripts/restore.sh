#!/usr/bin/env bash
# Restore the database from a backup file. DESTRUCTIVE: replaces current data.
set -euo pipefail
cd "$(dirname "$0")/.."
set -a; source .env; set +a

file="${1:?usage: scripts/restore.sh backups/daily/db_YYYY-MM-DD_HHMM.sql.gz}"
[ -f "$file" ] || { echo "file not found: $file" >&2; exit 1; }
gzip -t "$file"

read -r -p "This REPLACES the database '$POSTGRES_DB' with $file. Type YES to continue: " answer
[ "$answer" = "YES" ] || { echo "cancelled"; exit 1; }

docker compose stop app
gunzip -c "$file" | docker compose exec -T db psql -v ON_ERROR_STOP=1 -U "$POSTGRES_USER" -d "$POSTGRES_DB"
docker compose start app
echo "restore ok from $file"
