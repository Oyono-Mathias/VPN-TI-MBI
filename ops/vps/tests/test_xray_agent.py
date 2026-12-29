import json
import tempfile
import unittest
from pathlib import Path
from unittest.mock import Mock

from ops.vps.xray_agent import XrayAgent, event_id, parse_stats


class FakeResponse:
    def __init__(self, payload):
        self.payload = json.dumps({"ok": True, "data": payload}).encode()

    def __enter__(self): return self
    def __exit__(self, *_): return False
    def read(self): return self.payload


class XrayAgentTests(unittest.TestCase):
    def test_parse_compteurs_par_client(self):
        stats = {"stat": [
            {"name": "user>>>uid-123>>>traffic>>>uplink", "value": 125},
            {"name": "user>>>uid-123>>>traffic>>>downlink", "value": 375},
            {"name": "user>>>autre>>>traffic>>>uplink", "value": 10},
            {"name": "inbound>>>vless>>>traffic>>>uplink", "value": 999},
        ]}
        self.assertEqual(parse_stats(stats), {
            "uid-123": {"uploadBytes": 125, "downloadBytes": 375},
            "autre": {"uploadBytes": 10, "downloadBytes": 0},
        })

    def test_identifiant_evenement_deterministe(self):
        first = event_id("session", "uid", 10, 20)
        self.assertEqual(first, event_id("session", "uid", 10, 20))
        self.assertNotEqual(first, event_id("session", "uid", 11, 20))

    def test_envoi_compteurs_et_coupure_quota_zero(self):
        with tempfile.TemporaryDirectory() as directory:
            state_file = str(Path(directory) / "state.json")
            runner = Mock()
            runner.return_value.stdout = json.dumps({"stat": [
                {"name": "user>>>uid-123>>>traffic>>>uplink", "value": 100},
                {"name": "user>>>uid-123>>>traffic>>>downlink", "value": 200},
            ]})
            opener = Mock(side_effect=[
                FakeResponse({"userUid": "uid-123", "deltaBytes": 300, "remainingBytes": 0, "accessAllowed": False}),
                FakeResponse({"revoked": []}),
            ])
            agent = XrayAgent("http://127.0.0.1:8081", "test-token",
                              state_file=state_file, runner=runner, opener=opener)
            result = agent.run_once()
            self.assertEqual(result["clientsRead"], 1)
            self.assertIn("uid-123", result["revokedClients"])
            self.assertTrue(any(call.args[0][2] == "rmu" for call in runner.call_args_list))
            self.assertTrue(Path(state_file).exists())

    def test_coupure_expiration_sans_nouveau_trafic(self):
        with tempfile.TemporaryDirectory() as directory:
            runner = Mock()
            runner.return_value.stdout = json.dumps({"stat": []})
            opener = Mock(return_value=FakeResponse({
                "revoked": [{"userUid": "uid-expired", "email": "uid-expired", "reason": "expired"}]
            }))
            agent = XrayAgent("http://127.0.0.1:8081", "test-token",
                              state_file=str(Path(directory) / "state.json"),
                              runner=runner, opener=opener)
            result = agent.run_once()
            self.assertIn("uid-expired", result["revokedClients"])
            self.assertTrue(any(call.args[0][-1] == "uid-expired" for call in runner.call_args_list))


    def test_revocation_reappliquee_apres_redemarrage_xray(self):
        with tempfile.TemporaryDirectory() as directory:
            runner = Mock()
            runner.return_value.stdout = json.dumps({"stat": []})
            opener = Mock(return_value=FakeResponse({
                "revoked": [{"userUid": "uid-expired", "email": "uid-expired", "reason": "expired"}]
            }))
            agent = XrayAgent("http://127.0.0.1:8081", "test-token",
                              state_file=str(Path(directory) / "state.json"),
                              runner=runner, opener=opener)
            agent.run_once()
            agent.run_once()
            removals = [call for call in runner.call_args_list if call.args[0][2] == "rmu"]
            self.assertEqual(len(removals), 2)

    def test_compteur_negatif_refuse(self):
        with self.assertRaises(ValueError):
            parse_stats({"stat": [{"name": "user>>>uid>>>traffic>>>uplink", "value": -1}]})


if __name__ == "__main__":
    unittest.main()
