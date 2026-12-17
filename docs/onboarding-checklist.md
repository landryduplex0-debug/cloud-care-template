# Client onboarding checklist

- [ ] Signed service agreement and setup fee received
- [ ] Client contact + emergency contact (name, phone, email)
- [ ] Domain name and who controls DNS
- [ ] Client's own cloud account created; you have limited access (not the root login)
- [ ] Server created (size, region) on the client's account
- [ ] SSH key added, `scripts/harden.sh` executed, new SSH session tested
- [ ] `.env` filled with strong, unique passwords (stored in a password manager)
- [ ] Stack deployed, HTTPS works, `/health` returns ok
- [ ] Backup cron installed, off-site copy configured
- [ ] Restore test passed (`scripts/test-restore.sh`)
- [ ] Uptime Kuma monitors + alert channel configured and tested
- [ ] Runbook delivered to the client
- [ ] First monthly report date agreed
