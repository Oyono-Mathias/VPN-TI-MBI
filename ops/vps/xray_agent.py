#!/usr/bin/env python3
"""Agent Xray : relève les compteurs et applique les coupures demandées par l'API."""

import argparse
import hashlib
import json
import os
import re
import subprocess
import tempfile
import time
import urllib.request
import uuid
from pathlib import Path

STAT_NAME = re.compile(r"^user>>>([A-Za-z0-9_-]{1,128})>>>traffic>>>(uplink|downlink)$")


def parse_stats(payload):
    if isinstance(payload, str):
        payload = json.loads(payload)
    entries = payload.get("stat", payload.get("stats", []))
    result = {}
    for item in entries:
        match = STAT_NAME.fullmatch(str(item.get("name", "")))
        if not match:
            continue
        uid, direction = match.groups()
        value = int(item.get("value", 0))
        if value < 0:
            raise ValueError("Compteur Xray négatif.")
        result.setdefault(uid, {"uploadBytes": 0, "downloadBytes": 0})
        result[uid]["uploadBytes" if direction == "uplink" else "downloadBytes"] = value
    return result


def event_id(session_id, uid, upload, download):
    raw = f"{session_id}|{uid}|{upload}|{download}".encode("utf-8")
    return hashlib.sha256(raw).hexdigest()[:32]


def read_state(path):
    try:
        value = json.loads(Path(path).read_text(encoding="utf-8"))
        if not isinstance(value, dict) or not isinstance(value.get("clients"), dict):
            raise ValueError("État agent invalide.")
        return value
    except FileNotFoundError:
        return {"clients": {}, "revoked": []}


def write_state(path, state):
    target = Path(path)
    target.parent.mkdir(parents=True, exist_ok=True)
    fd, temporary = tempfile.mkstemp(prefix="agent-state-", dir=str(target.parent))
    try:
        os.fchmod(fd, 0o600)
        with os.fdopen(fd, "w", encoding="utf-8") as stream:
            json.dump(state, stream, separators=(",", ":"), sort_keys=True)
            stream.flush()
            os.fsync(stream.fileno())
        os.replace(temporary, target)
        os.chmod(target, 0o600)
    finally:
        if os.path.exists(temporary):
            os.unlink(temporary)


def request_json(url, token, payload=None, opener=urllib.request.urlopen):
    body = None if payload is None else json.dumps(payload).encode("utf-8")
    request = urllib.request.Request(
        url, data=body, method="GET" if payload is None else "POST",
        headers={"Accept": "application/json", "Content-Type": "application/json",
                 "x-vpn-agent-token": token},
    )
    with opener(request, timeout=10) as response:
        result = json.loads(response.read().decode("utf-8"))
    if not result.get("ok"):
        raise RuntimeError(result.get("error", "Réponse API refusée."))
    return result.get("data", {})


class XrayAgent:
    def __init__(self, api_url, token, xray_bin="/usr/local/bin/xray",
                 xray_api="127.0.0.1:10085", inbound_tag="vless-reality",
                 state_file="/var/lib/vpn-ti-mbi-agent/state.json",
                 runner=subprocess.run, opener=urllib.request.urlopen):
        if not token:
            raise ValueError("VPN_AGENT_TOKEN absent.")
        self.api_url = api_url.rstrip("/")
        self.token = token
        self.xray_bin = xray_bin
        self.xray_api = xray_api
        self.inbound_tag = inbound_tag
        self.state_file = state_file
        self.runner = runner
        self.opener = opener

    def _command(self, args):
        return self.runner(args, check=True, capture_output=True, text=True, timeout=10)

    def _remove_client(self, email):
        if not re.fullmatch(r"[A-Za-z0-9_-]{1,128}", email):
            raise ValueError("Identifiant client Xray invalide.")
        self.runner(
            [self.xray_bin, "api", "rmu", f"--server={self.xray_api}",
             f"-tag={self.inbound_tag}", email],
            check=False, capture_output=True, text=True, timeout=10,
        )

    def run_once(self):
        query = self._command([
            self.xray_bin, "api", "statsquery",
            f"--server={self.xray_api}", "-pattern=user>>>", "-reset=false",
        ])
        counters = parse_stats(query.stdout)
        state = read_state(self.state_file)
        clients = state["clients"]
        removed_this_run = set()

        for uid, current in sorted(counters.items()):
            upload, download = current["uploadBytes"], current["downloadBytes"]
            previous = clients.get(uid)
            if previous is None:
                previous = {"sessionId": uuid.uuid4().hex, "uploadBytes": 0, "downloadBytes": 0}
            session = previous["sessionId"]
            if upload < int(previous["uploadBytes"]) or download < int(previous["downloadBytes"]):
                session = uuid.uuid4().hex
                previous = {"sessionId": session, "uploadBytes": 0, "downloadBytes": 0}
            if upload == int(previous["uploadBytes"]) and download == int(previous["downloadBytes"]):
                clients[uid] = previous
                continue

            # Persister la session AVANT l'envoi : après un arrêt brutal, le même événement
            # garde le même identifiant et le backend peut l'ignorer sans double débit.
            clients[uid] = previous
            write_state(self.state_file, state)
            identifier = event_id(session, uid, upload, download)
            result = request_json(
                self.api_url + "/v1/agent/traffic", self.token,
                {"userUid": uid, "sessionId": session, "eventId": identifier,
                 "uploadBytes": upload, "downloadBytes": download},
                opener=self.opener,
            )
            clients[uid] = {"sessionId": session, "uploadBytes": upload, "downloadBytes": download}
            if result.get("accessAllowed") is False:
                self._remove_client(uid)
                removed_this_run.add(uid)
                state["revoked"] = sorted(set(state.get("revoked", [])) | {uid})
            write_state(self.state_file, state)

        # Détecte les expirations même quand le client ne génère plus de trafic.
        status = request_json(
            self.api_url + "/v1/agent/access-status", self.token, opener=self.opener,
        )
        for client in status.get("revoked", []):
            email = str(client.get("email", ""))
            if email and email not in removed_this_run:
                # Réappliquer après chaque redémarrage éventuel de Xray : rmu ne modifie pas le fichier de config.
                self._remove_client(email)
                removed_this_run.add(email)
                state["revoked"] = sorted(set(state.get("revoked", [])) | {email})
        write_state(self.state_file, state)
        return {"clientsRead": len(counters), "revokedClients": sorted(state.get("revoked", []))}


def main():
    parser = argparse.ArgumentParser()
    parser.add_argument("--once", action="store_true")
    args = parser.parse_args()
    agent = XrayAgent(
        api_url=os.environ.get("VPN_AGENT_API_URL", "http://127.0.0.1:8081"),
        token=os.environ.get("VPN_AGENT_TOKEN", ""),
        xray_bin=os.environ.get("XRAY_BIN", "/usr/local/bin/xray"),
        xray_api=os.environ.get("XRAY_API", "127.0.0.1:10085"),
        inbound_tag=os.environ.get("XRAY_INBOUND_TAG", "vless-reality"),
        state_file=os.environ.get("VPN_AGENT_STATE", "/var/lib/vpn-ti-mbi-agent/state.json"),
    )
    while True:
        try:
            print(json.dumps(agent.run_once(), ensure_ascii=False), flush=True)
        except Exception as error:
            print(f"Agent Xray : {error}", flush=True)
            if args.once:
                raise
        if args.once:
            return
        time.sleep(int(os.environ.get("VPN_AGENT_INTERVAL_SECONDS", "20")))


if __name__ == "__main__":
    main()
