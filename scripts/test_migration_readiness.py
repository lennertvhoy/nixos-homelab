#!/usr/bin/env python3
"""Schema tests for lennert-migration-readiness."""

from __future__ import annotations

import json
import subprocess
import sys
import unittest
from pathlib import Path

REPO_ROOT = Path(__file__).resolve().parent.parent
SCRIPT = REPO_ROOT / "scripts" / "bin" / "lennert-migration-readiness"


class TestMigrationReadiness(unittest.TestCase):
    def run_cmd(self, *args):
        return subprocess.run(
            [str(SCRIPT)] + list(args),
            capture_output=True,
            text=True,
            cwd=str(REPO_ROOT),
        )

    def test_help(self):
        result = self.run_cmd("--help")
        self.assertEqual(result.returncode, 0)
        self.assertIn("Usage:", result.stdout)

    def test_json_schema(self):
        result = self.run_cmd("--json")
        self.assertIn(result.returncode, (0, 1, 2))
        data = json.loads(result.stdout)
        self.assertIn(data["verdict"], {"PASS", "WARN", "BLOCKED"})
        self.assertIn("approval_state", data)
        self.assertIn("release_readiness", data)
        self.assertIn("hardware_scan", data)
        self.assertIn("backup_target", data)
        self.assertIn("persistent_vm_state", data)
        self.assertIsInstance(data["blockers"], list)
        self.assertIsInstance(data["warnings"], list)
        self.assertIsInstance(data["required_actions"], list)
        self.assertIsInstance(data["hardware_blockers"], list)
        self.assertIsInstance(data["hardware_warnings"], list)

    def test_text_output(self):
        result = self.run_cmd()
        self.assertIn(result.returncode, (0, 1, 2))
        self.assertIn("Migration Readiness Report", result.stdout)
        self.assertIn("Verdict:", result.stdout)


if __name__ == "__main__":
    unittest.main()
