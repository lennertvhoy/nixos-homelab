#!/usr/bin/env python3
"""Tests for scripts/guard_action.py."""

from __future__ import annotations

import json
import os
import subprocess
import sys
import tempfile
import unittest
from pathlib import Path

REPO_ROOT = Path(__file__).resolve().parent.parent
SCRIPT = REPO_ROOT / "scripts" / "guard_action.py"
APPROVALS_DIR = REPO_ROOT / ".local-approvals"


class TestGuardAction(unittest.TestCase):
    def setUp(self):
        # Ensure no stray approvals interfere.
        self._saved_approvals = None
        if APPROVALS_DIR.exists():
            self._saved_approvals = tempfile.mkdtemp()
            for f in APPROVALS_DIR.iterdir():
                if f.is_file():
                    (Path(self._saved_approvals) / f.name).write_bytes(f.read_bytes())
            for f in APPROVALS_DIR.iterdir():
                if f.is_file():
                    f.unlink()
        else:
            APPROVALS_DIR.mkdir(parents=True, exist_ok=True)

    def tearDown(self):
        for f in APPROVALS_DIR.iterdir():
            if f.is_file():
                f.unlink()
        if self._saved_approvals:
            src = Path(self._saved_approvals)
            for f in src.iterdir():
                (APPROVALS_DIR / f.name).write_bytes(f.read_bytes())

    def run_guard(self, *args):
        env = os.environ.copy()
        env["PYTHONPATH"] = ""
        return subprocess.run(
            [sys.executable, str(SCRIPT)] + list(args),
            capture_output=True,
            text=True,
            env=env,
            cwd=str(REPO_ROOT),
        )

    def test_safe_action_allowed(self):
        result = self.run_guard("--action", "build-vm")
        self.assertEqual(result.returncode, 0)
        self.assertIn("APPROVED", result.stdout)

    def test_dangerous_action_refused_without_approval(self):
        result = self.run_guard("--action", "switch")
        self.assertEqual(result.returncode, 1)
        self.assertIn("refused", result.stderr.lower())

    def test_disk_action_refused_without_disk(self):
        result = self.run_guard("--action", "format-disk")
        self.assertEqual(result.returncode, 1)

    def test_approval_allows_guarded_action(self):
        path = APPROVALS_DIR / "switch-ff-baremetal.yaml"
        path.write_text(
            "action: switch\nhost: ff-baremetal\ncreated: 2026-06-27T18:00:00+00:00\n"
            "expires: 2099-06-27T19:00:00+00:00\nconfirmation_phrase: I_APPROVE\nreason: test\n"
        )
        result = self.run_guard("--action", "switch", "--host", "ff-baremetal")
        self.assertEqual(result.returncode, 0)
        self.assertIn("APPROVED", result.stdout)

    def test_expired_approval_rejected(self):
        path = APPROVALS_DIR / "switch-ff-baremetal.yaml"
        path.write_text(
            "action: switch\nhost: ff-baremetal\ncreated: 2020-06-27T18:00:00+00:00\n"
            "expires: 2020-06-27T19:00:00+00:00\nconfirmation_phrase: I_APPROVE\nreason: test\n"
        )
        result = self.run_guard("--action", "switch", "--host", "ff-baremetal")
        self.assertEqual(result.returncode, 1)
        self.assertIn("expired", result.stderr.lower())

    def test_wrong_host_rejected(self):
        path = APPROVALS_DIR / "switch-wrong.yaml"
        path.write_text(
            "action: switch\nhost: other-host\ncreated: 2026-06-27T18:00:00+00:00\n"
            "expires: 2099-06-27T19:00:00+00:00\nconfirmation_phrase: I_APPROVE\nreason: test\n"
        )
        result = self.run_guard("--action", "switch", "--host", "ff-baremetal")
        self.assertEqual(result.returncode, 1)

    def test_wrong_disk_rejected(self):
        path = APPROVALS_DIR / "format.yaml"
        path.write_text(
            "action: format-disk\nhost: ff-baremetal\ndisk: /dev/nvme0n1\n"
            "created: 2026-06-27T18:00:00+00:00\nexpires: 2099-06-27T19:00:00+00:00\n"
            "confirmation_phrase: I_APPROVE\nreason: test\n"
        )
        result = self.run_guard("--action", "format-disk", "--host", "ff-baremetal", "--disk", "/dev/sda")
        self.assertEqual(result.returncode, 1)

    def test_malformed_approval_rejected(self):
        path = APPROVALS_DIR / "bad.yaml"
        path.write_text("this is not yaml: : :")
        result = self.run_guard("--action", "switch", "--host", "ff-baremetal")
        self.assertEqual(result.returncode, 1)

    def test_json_output(self):
        result = self.run_guard("--action", "switch", "--host", "ff-baremetal", "--json")
        self.assertEqual(result.returncode, 1)
        data = json.loads(result.stdout)
        self.assertEqual(data["action"], "switch")
        self.assertEqual(data["host"], "ff-baremetal")
        self.assertFalse(data["approved"])


if __name__ == "__main__":
    unittest.main()
