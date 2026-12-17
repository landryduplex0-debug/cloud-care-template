# Runbook: <client name>

**Service URL:** https://
**Server:** provider / region / IP
**Support contact:** your name, phone, email, response time
**Client contact:** name, phone

## Where things are
- App folder on server: /opt/cloudcare
- Config: /opt/cloudcare/.env (passwords are in the password manager)
- Backups: /opt/cloudcare/backups and off-site remote

## Common actions
- Status: `docker compose ps` and `docker compose logs -f app`
- Restart: `docker compose restart app`
- Deploy a new version: set APP_VERSION in .env, then `docker compose up -d --build`
- Backup now: `./scripts/backup.sh`
- Restore: `./scripts/restore.sh backups/daily/<file>.sql.gz`

## If the site is down
1. Open Uptime Kuma (SSH tunnel: `ssh -L 3001:127.0.0.1:3001 user@server`, then http://localhost:3001)
2. `docker compose ps` then `docker compose logs --tail 100`
3. Restart the failing service; if the database is corrupt, restore the latest backup
4. Tell the client what happened and when it was fixed
