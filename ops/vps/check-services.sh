#!/usr/bin/env bash
set -Eeuo pipefail
failed=0
for unit in xray.service vpn-ti-mbi-api.service; do
  if systemctl is-active --quiet "$unit"; then
    echo "OK : $unit actif"
  else
    echo "PANNE : $unit inactif"
    failed=1
    systemctl restart "$unit" || true
  fi
done
if [[ "$failed" -ne 0 && -n "${TELEGRAM_BOT_TOKEN:-}" && -n "${TELEGRAM_CHAT_ID:-}" ]]; then
  curl --fail --silent --show-error --max-time 10     -d "chat_id=$TELEGRAM_CHAT_ID" --data-urlencode "text=ALERTE VPN TI MBI : un service était arrêté. Redémarrage demandé."     "https://api.telegram.org/bot${TELEGRAM_BOT_TOKEN}/sendMessage" >/dev/null || true
fi
exit "$failed"
