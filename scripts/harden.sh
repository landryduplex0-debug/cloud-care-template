#!/usr/bin/env bash
# Basic hardening for a fresh Ubuntu/Debian server. Run as root: sudo bash scripts/harden.sh
# IMPORTANT: add your SSH public key to the server BEFORE running (password login gets disabled).
set -euo pipefail
[ "$(id -u)" -eq 0 ] || { echo "run as root (sudo)" >&2; exit 1; }

user="${SUDO_USER:-root}"
home="$(getent passwd "$user" | cut -d: -f6)"
if [ ! -s "$home/.ssh/authorized_keys" ]; then
  echo "No SSH key in $home/.ssh/authorized_keys. Add one first, or you will lock yourself out." >&2
  exit 1
fi

apt-get update -y
DEBIAN_FRONTEND=noninteractive apt-get install -y ufw fail2ban unattended-upgrades

# Firewall: only SSH, HTTP, HTTPS
ufw default deny incoming
ufw default allow outgoing
ufw allow 22/tcp
ufw allow 80/tcp
ufw allow 443/tcp
ufw --force enable

# SSH: keys only, no root login
cat > /etc/ssh/sshd_config.d/99-hardening.conf <<'CONF'
PasswordAuthentication no
PermitRootLogin no
CONF
sshd -t && systemctl reload ssh || systemctl reload sshd

# Brute-force protection and automatic security updates
systemctl enable --now fail2ban
dpkg-reconfigure -f noninteractive unattended-upgrades

echo "Hardening done. Test a NEW ssh session before closing this one."
echo "Note: Docker-published ports can bypass ufw; this kit only publishes 80/443 and 127.0.0.1:3001."
