#!/usr/bin/env python3
"""
Unit and smoke tests for lennert-hw-scan.

Run directly:
    python3 scripts/test_hw_scan.py

Or with pytest:
    pytest scripts/test_hw_scan.py
"""

import importlib.util
import json
import os
import re
import subprocess
import sys
import unittest
from pathlib import Path

REPO_ROOT = Path(__file__).resolve().parent.parent
SCRIPT_PATH = REPO_ROOT / "scripts" / "bin" / "lennert-hw-scan"
FIXTURES_DIR = REPO_ROOT / "fixtures" / "hw_scan_fake"


def load_hwscan():
    """Load the hyphenated script as a module for unit testing."""
    from importlib.machinery import SourceFileLoader

    module = SourceFileLoader("hwscan", str(SCRIPT_PATH)).load_module()
    return module


hwscan = load_hwscan()


def fixture_text(name: str) -> str:
    return (FIXTURES_DIR / name).read_text(encoding="utf-8")


class TestRedaction(unittest.TestCase):
    def test_redacts_mac_uuid_serial_disk_id_hostname(self):
        sample = fixture_text("redaction_sample.txt")
        redacted = hwscan.redact_text(sample, hostname="my-secret-laptop")

        # MACs must be gone.
        self.assertNotRegex(redacted, r"([0-9A-Fa-f]{2}[:-]){5}[0-9A-Fa-f]{2}")
        # UUIDs must be gone.
        self.assertNotRegex(
            redacted,
            r"[0-9a-fA-F]{8}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{12}",
        )
        # Disk by-id paths must be gone.
        self.assertNotIn("/dev/disk/by-id/", redacted)
        # WWNs must be gone.
        self.assertNotIn("wwn-0x", redacted)
        # Hostname must be gone.
        self.assertNotIn("my-secret-laptop", redacted)
        # Raw serial value must be gone.
        self.assertNotIn("S5HNX0WNB00000", redacted)

        # Redaction tokens should be present.
        self.assertIn(hwscan.REDACT_TOKENS["mac"], redacted)
        self.assertIn(hwscan.REDACT_TOKENS["uuid"], redacted)
        self.assertIn(hwscan.REDACT_TOKENS["disk_id"], redacted)
        self.assertIn(hwscan.REDACT_TOKENS["hostname"], redacted)

    def test_redact_value_handles_nested_structures(self):
        data = {
            "name": "aa:bb:cc:dd:ee:ff",
            "nested": {"uuid": "550e8400-e29b-41d4-a716-446655440000"},
            "list": ["/dev/disk/by-id/nvme-foo"],
        }
        redacted = hwscan.redact_value(data)
        self.assertEqual(redacted["name"], hwscan.REDACT_TOKENS["mac"])
        self.assertEqual(redacted["nested"]["uuid"], hwscan.REDACT_TOKENS["uuid"])
        self.assertEqual(redacted["list"][0], hwscan.REDACT_TOKENS["disk_id"])


class TestParsers(unittest.TestCase):
    def test_parse_cpuinfo_detects_intel_vmx(self):
        text = fixture_text("proc_cpuinfo")
        result = hwscan.parse_cpuinfo(text, fallback_arch="x86_64")
        self.assertIn("i7-13700K", result["model"])
        self.assertEqual(result["virtualization"], "yes")
        self.assertIn("vmx", result["flags"])
        self.assertEqual(result["architecture"], "x86_64")

    def test_parse_cpuinfo_lscpu_architecture(self):
        lscpu = "Architecture:\tarm64\n"
        result = hwscan.parse_cpuinfo("model name\t: Fake CPU", lscpu, "unknown")
        self.assertEqual(result["architecture"], "arm64")

    def test_parse_lspci_gpu_detects_nvidia(self):
        text = fixture_text("lspci_nnk.txt")
        gpus = hwscan.parse_lspci_gpu(text)
        self.assertEqual(len(gpus), 1)
        gpu = gpus[0]
        self.assertEqual(gpu["vendor"], "NVIDIA")
        self.assertIn("GeForce RTX 3060", gpu["model"])
        self.assertEqual(gpu["driver_note"], "nvidia")

    def test_parse_lsblk_storage(self):
        text = fixture_text("lsblk.txt")
        devices = hwscan.parse_lsblk_storage(text)
        names = [d["name"] for d in devices]
        self.assertIn("nvme0n1", names)
        self.assertIn("zram0", names)
        nvme = next(d for d in devices if d["name"] == "nvme0n1")
        self.assertIn("review partitioning before bare-metal install", nvme["risk_signals"])
        zram = next(d for d in devices if d["name"] == "zram0")
        self.assertIn("zram block device", zram["risk_signals"][0])

    def test_parse_ip_link(self):
        text = fixture_text("ip_link.txt")
        devices = hwscan.parse_ip_link(text)
        types = {d["type"] for d in devices}
        self.assertIn("ethernet", types)
        self.assertIn("wifi", types)
        # MAC addresses should not leak into parsed device records.
        for dev in devices:
            self.assertNotRegex(dev["name"], r"([0-9A-Fa-f]{2}[:-]){5}[0-9A-Fa-f]{2}")

    def test_classify_risks_detects_nvidia_warning(self):
        data = {
            "cpu": {"virtualization": "yes"},
            "boot": {"mode": "UEFI", "secure_boot": "disabled"},
            "memory": {"total_bytes": 32 * 1024 ** 3},
            "gpu": [{"vendor": "NVIDIA"}],
            "network": [],
            "power": {"battery_present": False},
            "nix": {"available": True},
            "virtualization_readiness": {
                "kvm": "/dev/kvm present",
                "libvirt": "virsh reachable",
            },
            "storage": [],
            "missing_tools": [],
        }
        verdict, blockers, warnings, notes = hwscan.classify_risks(data)
        self.assertEqual(verdict, "WARN")
        self.assertFalse(blockers)
        self.assertTrue(any("NVIDIA" in w for w in warnings))

    def test_classify_risks_detects_blockers(self):
        data = {
            "cpu": {"virtualization": "no"},
            "boot": {"mode": "BIOS"},
            "memory": {"total_bytes": 4 * 1024 ** 3},
            "gpu": [],
            "network": [],
            "power": {"battery_present": False},
            "nix": {"available": False},
            "virtualization_readiness": {
                "kvm": "/dev/kvm missing",
                "libvirt": "virsh not available",
            },
            "storage": [],
            "missing_tools": ["lsblk (storage layout)"],
        }
        verdict, blockers, warnings, notes = hwscan.classify_risks(data)
        self.assertEqual(verdict, "BLOCKED")
        self.assertTrue(any("virtualization" in b.lower() for b in blockers))
        self.assertTrue(any("BIOS" in b for b in blockers))


class TestSmoke(unittest.TestCase):
    def run_scan(self, *extra_args):
        return subprocess.run(
            [sys.executable, str(SCRIPT_PATH)] + list(extra_args),
            capture_output=True,
            text=True,
        )

    def test_help_works(self):
        result = self.run_scan("--help")
        self.assertEqual(result.returncode, 0)
        self.assertIn("usage:", result.stdout.lower())

    def test_json_schema(self):
        result = self.run_scan("--json")
        # Exit code 1 is acceptable for warnings/blockers; 2 means scanner failure.
        self.assertIn(result.returncode, (0, 1))
        data = json.loads(result.stdout)
        self.assertEqual(data["schema_version"], hwscan.SCHEMA_VERSION)
        self.assertIn(data["scan_verdict"], {"PASS", "WARN", "BLOCKED"})
        self.assertIn("blockers", data)
        self.assertIn("warnings", data)
        self.assertIn("risk_notes", data)
        self.assertIn("cpu", data)
        self.assertIn("host", data)

    def test_json_redacted_by_default(self):
        result = self.run_scan("--json")
        self.assertIn(result.returncode, (0, 1))
        text = result.stdout
        # No MAC addresses should be present.
        self.assertNotRegex(text, r"([0-9A-Fa-f]{2}[:-]){5}[0-9A-Fa-f]{2}")
        # No UUIDs should be present.
        self.assertNotRegex(
            text,
            r"[0-9a-fA-F]{8}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{12}",
        )
        data = json.loads(text)
        self.assertTrue(data["redacted"])
        self.assertFalse(data["no_redact_requested"])

    def test_no_redact_flag(self):
        result = self.run_scan("--no-redact", "--json")
        self.assertIn(result.returncode, (0, 1))
        data = json.loads(result.stdout)
        self.assertTrue(data["no_redact_requested"])
        self.assertFalse(data["redacted"])

    def test_text_output_is_readable(self):
        result = self.run_scan()
        self.assertIn(result.returncode, (0, 1))
        self.assertIn("Hardware Compatibility Scan", result.stdout)
        self.assertIn("Scan verdict:", result.stdout)


if __name__ == "__main__":
    unittest.main()
