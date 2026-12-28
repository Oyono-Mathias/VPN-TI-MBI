#!/usr/bin/env bash
set -Eeuo pipefail
if [[ "${EUID}" -ne 0 ]]; then echo "Lance ce script avec sudo."; exit 1; fi
command -v xray >/dev/null || { echo "Binaire Xray officiel absent. Installe-le après vérification de son empreinte officielle."; exit 1; }
systemctl cat xray.service >/dev/null 2>&1 || { echo "Service systemd xray.service absent."; exit 1; }
command -v python3 >/dev/null
install -d -o root -g root -m 0700 /etc/xray /etc/vpn-ti-mbi/secrets
umask 077
KEY_OUTPUT="$(xray x25519)"
PRIVATE_KEY="$(printf '%s\n' "$KEY_OUTPUT" | sed -nE 's/^(PrivateKey|Private key):[[:space:]]*//p' | head -n1)"
PUBLIC_KEY="$(printf '%s\n' "$KEY_OUTPUT" | sed -nE 's/^(Password|PublicKey|Public key):[[:space:]]*//p' | head -n1)"
if [[ -z "$PRIVATE_KEY" || -z "$PUBLIC_KEY" ]]; then
  echo "Format de sortie xray x25519 non reconnu. Aucune configuration écrite."
  exit 1
fi
CLIENT_UUID="$(xray uuid)"
SHORT_ID="$(openssl rand -hex 8)"
TMP="$(mktemp /etc/xray/config.XXXXXX)"
trap 'rm -f "$TMP"' EXIT
PRIVATE_KEY="$PRIVATE_KEY" CLIENT_UUID="$CLIENT_UUID" SHORT_ID="$SHORT_ID" python3 - "$TMP" <<'PY'
import json, os, sys
config = {
 "log":{"loglevel":"warning"},
 "stats":{},
 "api":{"tag":"api","services":["StatsService","HandlerService"]},
 "policy":{"levels":{"0":{"statsUserUplink":True,"statsUserDownlink":True}}},
 "inbounds":[
  {"tag":"api-in","listen":"127.0.0.1","port":10085,"protocol":" dokodemo-door".strip(),"settings":{"address":"127.0.0.1"}," Sniffing":{}},
  {"tag":"vless-reality","listen":"0.0.0.0","port":443,"protocol":"vless",
   "settings":{"clients":[{"id":os.environ["CLIENT_UUID"],"email":"bootstrap-user","flow":"xtls-rprx-vision"}],"decryption":"none"},
   "streamSettings":{"network":"tcp","security":"reality","realitySettings":{
    "show":False,"dest":"www.cloudflare.com:443","xver":0,
    "serverNames":["www.cloudflare.com"],"privateKey":os.environ["PRIVATE_KEY"],
    "shortIds":[os.environ["SHORT_ID"]]}}}
 ],
 "outbounds":[{"protocol":"freedom","tag":"direct"},{"protocol":"blackhole","tag":"blocked"}],
 "routing":{"rules":[{"type":"field","inboundTag":["api-in"],"outboundTag":"api"}]}
}
config["inbounds"][0].pop(" Sniffing",None)
with open(sys.argv[1],"w",encoding="utf-8") as f: json.dump(config,f,indent=2)
PY
install -o root -g root -m 0600 "$TMP" /etc/xray/config.json
xray run -test -config /etc/xray/config.json
systemctl restart xray
printf 'Xray configuré. Clé publique client (à conserver côté serveur pour la future configuration signée) : %s\n' "$PUBLIC_KEY"
echo "La clé privée reste dans /etc/xray/config.json, mode 600. Ne la copie jamais dans GitHub ni dans le téléphone."
