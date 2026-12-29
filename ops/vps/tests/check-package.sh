#!/usr/bin/env bash
set -Eeuo pipefail
ROOT="$(cd "$(dirname "$0")/../../.." && pwd)"
for f in "$ROOT"/ops/vps/*.sh "$ROOT"/ops/vps/tests/*.sh; do bash -n "$f"; done
python3 - "$ROOT" <<'PY'
from pathlib import Path
import sys
root=Path(sys.argv[1])
required=[
 "ops/vps/install-base.sh","ops/vps/install-backend.sh",
 "ops/vps/configure-xray.sh","ops/vps/check-services.sh",
 "ops/vps/xray_agent.py","ops/vps/vpn-ti-mbi-agent.service",
 "ops/vps/vpn-ti-mbi-monitor.service","ops/vps/vpn-ti-mbi-monitor.timer",
]
for name in required:
 p=root/name
 assert p.is_file() and p.stat().st_size, f"Fichier manquant : {name}"
for p in (root/"ops/vps").rglob("*"):
 if p.is_file() and p.suffix not in {".md",".service",".timer"}:
  data=p.read_bytes()
  assert (b"BEGIN " + b"PRIVATE KEY") not in data, f"Clé privée trouvée dans {p}"
  assert (b"AI" + b"za") not in data, f"Clé API potentielle trouvée dans {p}"
print("Simulation statique VPS : fichiers présents, scripts Bash valides, aucun marqueur de clé privée.")
PY

python3 -m unittest discover -s "$ROOT/ops/vps/tests" -p "test_*.py" -v
