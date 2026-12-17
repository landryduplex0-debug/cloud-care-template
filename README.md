# Cloud Care starter kit

A reusable stack for hosting and maintaining a client's app: **app + PostgreSQL + Caddy (automatic HTTPS) + Uptime Kuma**, with backups, restore test and server hardening.

## Run it locally (free, no cloud needed)
```bash
make setup                    # creates .env from .env.example
nano .env                     # set a strong POSTGRES_PASSWORD
make up                       # build and start everything
curl -k https://localhost/health      # {"database":"up","status":"ok",...}
```
Uptime Kuma (monitoring): http://localhost:3001 (bound to the server's loopback; on a real server use `ssh -L 3001:127.0.0.1:3001 user@server`).

## Backups
```bash
make backup           # creates backups/daily/db_<date>.sql.gz
make test-restore     # proves the newest backup restores (uses a temporary database)
./scripts/restore.sh backups/daily/<file>.sql.gz    # real restore, asks for YES
```
Schedule with `crontab.example`. Set `RCLONE_REMOTE` in `.env` to copy backups off the server (install and configure rclone first).

## On a real server (client's own cloud account)
1. Create an Ubuntu VM, add your SSH public key.
2. `sudo bash scripts/harden.sh` (firewall 22/80/443, key-only SSH, fail2ban, auto-updates). Test a new SSH session before closing the old one.
3. Install Docker, copy this folder to `/opt/cloudcare`, set `DOMAIN=client-domain.com` and point its DNS A record to the server.
4. `make up`, install the cron jobs, configure Uptime Kuma alerts.
5. Hand over `docs/runbook-template.md` filled in.

## Replace the demo app
Put the client's app in `app/` (keep a Dockerfile, a `/health` endpoint and logs on stdout), and update the `app` service in `compose.yaml`.

## Docs
`docs/onboarding-checklist.md`, `docs/runbook-template.md`, `docs/monthly-report-template.md`

## Known limits
- Docker-published ports can bypass ufw; only publish what you intend.
- The demo app is minimal; adapt before using for real client data.
- A backup on the same server is not enough: configure the off-site copy.
