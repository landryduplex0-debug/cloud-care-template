#!/usr/bin/env bash
# Proves a backup is usable: restores the newest one into a temporary database
# (the live database is not touched) and counts the tables.
set -euo pipefail
cd "$(dirname "$0")/.."
set -a; source .env; set +a

BACKUP_DIR="${BACKUP_DIR:-./backups}"
latest="$(ls -1t "$BACKUP_DIR"/daily/*.gz | head -n1)"
[ -n "$latest" ] || { echo "no backup found" >&2; exit 1; }
tmpdb="restore_test_$$"
psql_() { docker compose exec -T db psql -v ON_ERROR_STOP=1 -U "$POSTGRES_USER" "$@"; }

trap 'psql_ -d postgres -c "DROP DATABASE IF EXISTS \"'"$tmpdb"'\"" >/dev/null' EXIT
psql_ -d postgres -c "CREATE DATABASE \"$tmpdb\"" >/dev/null
gunzip -c "$latest" | psql_ -d "$tmpdb" >/dev/null
tables="$(psql_ -d "$tmpdb" -At -c "SELECT count(*) FROM information_schema.tables WHERE table_schema='public'")"
[ "$tables" -ge 1 ] || { echo "restore test FAILED: no tables" >&2; exit 1; }
echo "restore test OK: $latest -> $tables table(s) restored"
