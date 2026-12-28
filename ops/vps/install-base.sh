#!/usr/bin/env bash
set -Eeuo pipefail

if [[ "${EUID}" -ne 0 ]]; then echo "Lance ce script avec sudo."; exit 1; fi
if [[ ! -s /root/.ssh/authorized_keys ]]; then
  echo "ARRÊT : ajoute et teste d'abord une clé SSH administrateur dans /root/.ssh/authorized_keys."
  exit 1
fi

export DEBIAN_FRONTEND=noninteractive
apt-get update
apt-get -y full-upgrade
apt-get install -y ca-certificates curl jq openssl uuid-runtime ufw fail2ban unattended-upgrades
systemctl enable --now unattended-upgrades
systemctl enable --now fail2ban

if ! id vpn-timbi >/dev/null 2>&1; then
  useradd --system --home-dir /opt/vpn-ti-mbi --create-home --shell /usr/sbin/nologin vpn-timbi
fi
install -d -o root -g vpn-timbi -m 0750 /opt/vpn-ti-mbi
install -d -o root -g vpn-timbi -m 0750 /etc/vpn-ti-mbi
install -d -o root -g root -m 0700 /etc/vpn-ti-mbi/secrets

ufw allow OpenSSH
ufw allow 443/tcp
ufw --force enable

cat >/etc/ssh/sshd_config.d/60-vpn-ti-mbi.conf <<'EOF'
PermitRootLogin prohibit-password
PasswordAuthentication no
KbdInteractiveAuthentication no
PubkeyAuthentication yes
EOF
sshd -t
systemctl reload ssh

echo "Base Ubuntu sécurisée. Vérifie une nouvelle connexion SSH avant de fermer ta session actuelle."
