"""Tests for K10 bus tools: tools/check-account-parity.py and tools/probe-machine-inventory.sh."""
from __future__ import annotations

import datetime as dt
import importlib.util
import json
import os
import pathlib
import shutil
import subprocess
import sys
import tempfile
import unittest
from unittest import mock

ROOT = pathlib.Path(__file__).resolve().parents[1]
_spec = importlib.util.spec_from_file_location("check_account_parity", ROOT / "tools" / "check-account-parity.py")
cap = importlib.util.module_from_spec(_spec)
_spec.loader.exec_module(cap)


def _bash() -> str | None:
    for c in (r"C:\Program Files\Git\bin\bash.exe", r"C:\Program Files\Git\usr\bin\bash.exe", shutil.which("bash")):
        if c and os.path.exists(c) and "system32" not in c.lower():
            return c
    return None


BASH = _bash()


class AccountParityAndInventory(unittest.TestCase):
    def setUp(self):
        self.tmp = pathlib.Path(tempfile.mkdtemp())
        self.home = self.tmp / "home"
        self.appdata = self.tmp / "appdata"
        (self.home / ".claude").mkdir(parents=True)
        (self.appdata / "Claude").mkdir(parents=True)
        self.inv = self.home / ".claude" / "machine-inventory.yaml"

    def tearDown(self):
        shutil.rmtree(self.tmp, ignore_errors=True)

    def _write_accounts(self, desktop_uuid: str | None, cli_uuid: str | None):
        if desktop_uuid is not None:
            (self.appdata / "Claude" / "config.json").write_text(
                json.dumps({"lastKnownAccountUuid": desktop_uuid}), encoding="utf-8"
            )
        if cli_uuid is not None:
            (self.home / ".claude.json").write_text(
                json.dumps({"oauthAccount": {"accountUuid": cli_uuid}}), encoding="utf-8"
            )

    def _write_inv(self, probed_under: str, generated_at: str):
        self.inv.write_text(
            f"generated_at: {generated_at}\n"
            f"probed_under: {probed_under}   # test\n",
            encoding="utf-8",
        )

    def test_fresh_inventory_matching_fingerprint_passes(self):
        now = dt.datetime(2026, 12, 8, 6, 0, 0, tzinfo=dt.timezone.utc)
        live = cap.fp("acct-123")
        self._write_inv(live, "2026-12-07T12:00:00Z")
        res = cap.check_inventory(self.inv, live, max_age_hours=168, now=now)
        self.assertEqual(res["status"], "FRESH")
        self.assertEqual(res["reasons"], [])

    def test_unknown_probed_under_is_stale(self):
        now = dt.datetime(2026, 12, 8, 6, 0, 0, tzinfo=dt.timezone.utc)
        self._write_inv("unknown", "2026-12-08T05:00:00Z")
        res = cap.check_inventory(self.inv, cap.fp("acct-123"), max_age_hours=168, now=now)
        self.assertEqual(res["status"], "STALE")
        self.assertTrue(any("unknown" in r for r in res["reasons"]))

    def test_mismatched_probed_under_is_stale(self):
        now = dt.datetime(2026, 12, 8, 6, 0, 0, tzinfo=dt.timezone.utc)
        self._write_inv(cap.fp("old-acct"), "2026-12-08T05:00:00Z")
        res = cap.check_inventory(self.inv, cap.fp("new-acct"), max_age_hours=168, now=now)
        self.assertEqual(res["status"], "STALE")
        self.assertTrue(any("!=" in r for r in res["reasons"]))

    def test_expired_inventory_is_stale(self):
        now = dt.datetime(2026, 12, 8, 6, 0, 0, tzinfo=dt.timezone.utc)
        live = cap.fp("acct-123")
        self._write_inv(live, "2026-11-20T00:00:00Z")
        res = cap.check_inventory(self.inv, live, max_age_hours=168, now=now)
        self.assertEqual(res["status"], "STALE")
        self.assertTrue(any("exceeds max" in r for r in res["reasons"]))

    def test_inventory_one_second_past_max_age_is_stale(self):
        """Nit #2: unrounded age_hours > max_age_hours flags 168h + 1s as STALE."""
        gen = dt.datetime(2026, 12, 1, 6, 0, 0, tzinfo=dt.timezone.utc)
        live = cap.fp("acct-123")
        self._write_inv(live, gen.isoformat().replace("+00:00", "Z"))

        exact_limit = cap.check_inventory(
            self.inv, live, max_age_hours=168, now=gen + dt.timedelta(hours=168)
        )
        self.assertEqual(exact_limit["status"], "FRESH")

        one_sec_past = cap.check_inventory(
            self.inv, live, max_age_hours=168, now=gen + dt.timedelta(hours=168, seconds=1)
        )
        self.assertEqual(one_sec_past["status"], "STALE")
        self.assertTrue(any("exceeds max" in r for r in one_sec_past["reasons"]))

    def test_default_cli_always_exits_zero_and_strict_exits_one_when_stale(self):
        self._write_accounts("acct-123", "acct-123")
        self._write_inv("unknown", dt.datetime.now(dt.timezone.utc).isoformat())
        env = dict(os.environ, HOME=str(self.home), USERPROFILE=str(self.home), APPDATA=str(self.appdata))
        p_default = subprocess.run(
            [sys.executable, str(ROOT / "tools" / "check-account-parity.py"), "--inventory", str(self.inv)],
            env=env, capture_output=True, text=True,
        )
        self.assertEqual(p_default.returncode, 0, p_default.stdout + p_default.stderr)
        self.assertIn("inventory STALE", p_default.stdout)

        p_strict = subprocess.run(
            [sys.executable, str(ROOT / "tools" / "check-account-parity.py"), "--inventory", str(self.inv), "--strict-inventory"],
            env=env, capture_output=True, text=True,
        )
        self.assertEqual(p_strict.returncode, 1, p_strict.stdout + p_strict.stderr)

    def test_strict_exits_zero_when_matched_and_fresh(self):
        self._write_accounts("acct-123", "acct-123")
        self._write_inv(cap.fp("acct-123"), dt.datetime.now(dt.timezone.utc).isoformat())
        env = dict(os.environ, HOME=str(self.home), USERPROFILE=str(self.home), APPDATA=str(self.appdata))
        p_strict = subprocess.run(
            [sys.executable, str(ROOT / "tools" / "check-account-parity.py"), "--inventory", str(self.inv), "--strict-inventory"],
            env=env, capture_output=True, text=True,
        )
        self.assertEqual(p_strict.returncode, 0, p_strict.stdout + p_strict.stderr)
        self.assertIn("inventory FRESH", p_strict.stdout)

    def test_print_fingerprint_returns_hash_on_match_and_refuses_drift(self):
        self._write_accounts("acct-123", "acct-123")
        env = dict(os.environ, HOME=str(self.home), USERPROFILE=str(self.home), APPDATA=str(self.appdata))
        ok = subprocess.run(
            [sys.executable, str(ROOT / "tools" / "check-account-parity.py"), "--print-fingerprint"],
            env=env, capture_output=True, text=True,
        )
        self.assertEqual(ok.returncode, 0, ok.stderr)
        self.assertEqual(ok.stdout.strip(), cap.fp("acct-123"))

        self._write_accounts("acct-123", "acct-999")
        drift = subprocess.run(
            [sys.executable, str(ROOT / "tools" / "check-account-parity.py"), "--print-fingerprint"],
            env=env, capture_output=True, text=True,
        )
        self.assertEqual(drift.returncode, 2)
        self.assertIn("DRIFT:", drift.stderr)

    @unittest.skipUnless(BASH, "no non-WSL bash available")
    def test_probe_script_auto_derives_fingerprint_and_replaces_retired_ids(self):
        self._write_accounts("acct-abc", "acct-abc")
        env = dict(os.environ, HOME=str(self.home), USERPROFILE=str(self.home), APPDATA=str(self.appdata))
        env.pop("PROBE_IDENTITY", None)
        env.pop("CLAUDE_MODELS", None)
        env.pop("CODEX_MODELS", None)
        p = subprocess.run(
            [BASH, (ROOT / "tools" / "probe-machine-inventory.sh").as_posix(), "--print-config"],
            env=env, capture_output=True, text=True, timeout=60,
        )
        self.assertEqual(p.returncode, 0, p.stdout + p.stderr)
        self.assertIn(f"probed_under: {cap.fp('acct-abc')}", p.stdout)
        self.assertNotIn("claude-opus-5", p.stdout)
        self.assertNotIn("gpt-5.6-sol", p.stdout)
        self.assertIn("opus:opus", p.stdout)

    @unittest.skipUnless(BASH, "no non-WSL bash available")
    def test_probe_script_refuses_when_accounts_drifted(self):
        self._write_accounts("acct-a", "acct-b")
        env = dict(os.environ, HOME=str(self.home), USERPROFILE=str(self.home), APPDATA=str(self.appdata))
        env.pop("PROBE_IDENTITY", None)
        p = subprocess.run(
            [BASH, (ROOT / "tools" / "probe-machine-inventory.sh").as_posix(), "--print-config"],
            env=env, capture_output=True, text=True, timeout=60,
        )
        self.assertEqual(p.returncode, 2, p.stdout + p.stderr)
        self.assertIn("REFUSE (R6.1)", p.stderr)

    @unittest.skipUnless(BASH, "no non-WSL bash available")
    def test_probe_script_refuses_unknown_parity_and_preserves_existing_inventory(self):
        """Finding #17: UNKNOWN parity must exit non-zero and leave machine-inventory.yaml untouched."""
        original = (
            "generated_at: 2026-12-08T01:00:00Z\n"
            "probed_under: deadbeef1234   # existing fresh inventory\n"
        )
        self.inv.write_text(original, encoding="utf-8")
        env = dict(
            os.environ,
            HOME=str(self.home),
            USERPROFILE=str(self.home),
            APPDATA=str(self.appdata),
            MACHINE_INVENTORY=str(self.inv),
        )
        env.pop("PROBE_IDENTITY", None)
        p = subprocess.run(
            [BASH, (ROOT / "tools" / "probe-machine-inventory.sh").as_posix()],
            env=env, capture_output=True, text=True, timeout=60,
        )
        self.assertNotEqual(p.returncode, 0, p.stdout + p.stderr)
        self.assertIn("REFUSE (R6.2)", p.stderr)
        self.assertIn("UNKNOWN", p.stderr)
        self.assertEqual(self.inv.read_text(encoding="utf-8"), original)

        opt_in = subprocess.run(
            [BASH, (ROOT / "tools" / "probe-machine-inventory.sh").as_posix(), "--allow-unknown-parity", "--print-config"],
            env=env, capture_output=True, text=True, timeout=60,
        )
        self.assertEqual(opt_in.returncode, 0, opt_in.stdout + opt_in.stderr)
        self.assertIn("probed_under: unknown", opt_in.stdout)


if __name__ == "__main__":
    unittest.main()
