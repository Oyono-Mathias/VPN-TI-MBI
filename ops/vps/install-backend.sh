#!/usr/bin/env bash
set -Eeuo pipefail
if [[ "${EUID}" -ne 0 ]]; then echo "Lance ce script avec sudo."; exit 1; fi
ROOT=/opt/vpn-ti-mbi
KEY=/etc/vpn-ti-mbi/secrets/firebase-service-account.json
if [[ ! -s "$ROOT/backend/src/index.js" ]]; then
  echo "Fichier backend/src/index.js absent. Transfère d'abord le dossier backend dans /opt/vpn-ti-mbi."
  exit 1
fi
if [[ ! -s "$KEY" ]]; then
  echo "Clé Firebase absente. Dépose-la toi-même sur le VPS dans $KEY (jamais dans GitHub)."
  exit 1
fi
chown root:vpn-timbi "$KEY"
chmod 0640 "$KEY"
cat >"$ROOT/backend/package.json" <<'EOF'
{"name":"vpn-ti-mbi-backend","private":true,"type":"module","engines":{"node":">=20"},"scripts":{"start":"node src/index.js"},"dependencies":{"express":"^5.1.0","firebase-admin":"^13.5.0"}}
EOF
cd "$ROOT/backend"
npm install --omit=dev
chown -R root:vpn-timbi "$ROOT/backend"
chmod -R u=rwX,g=rX,o= "$ROOT/backend"
cat >/etc/default/vpn-ti-mbi-api <<EOF
PORT=8081
GOOGLE_APPLICATION_CREDENTIALS=$KEY
EOF
chmod 0640 /etc/default/vpn-ti-mbi-api
chown root:vpn-timbi /etc/default/vpn-ti-mbi-api
cat >/etc/systemd/system/vpn-ti-mbi-api.service <<'EOF'
[Unit]
Description=API privée VPN TI MBI
After=network-online.target
Wants=network-online.target

[Service]
Type=simple
User=vpn-timbi
Group=vpn-timbi
WorkingDirectory=/opt/vpn-ti-mbi/backend
EnvironmentFile=/etc/default/vpn-ti-mbi-api
ExecStartPre=/usr/bin/test -s /etc/vpn-ti-mbi/secrets/firebase-service-account.json
ExecStart=/usr/bin/npm start
Restart=always
RestartSec=5
NoNewPrivileges=true
PrivateTmp=true
ProtectSystem=strict
ProtectHome=true
ReadWritePaths=/var/log/vpn-ti-mbi
UMask=0027

[Install]
WantedBy=multi-user.target
EOF
install -d -o vpn-timbi -g vpn-timbi -m 0750 /var/log/vpn-ti-mbi
install -d -o vpn-timbi -g vpn-timbi -m 0700 /var/lib/vpn-ti-mbi-agent
systemctl daemon-reload
systemctl enable --now vpn-ti-mbi-api
systemctl --no-pager --full status vpn-ti-mbi-api
