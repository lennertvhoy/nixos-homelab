#!/usr/bin/env python3
"""
guard_action.py — repo-controlled safety guard for dangerous Makefile targets.

Usage:
    scripts/guard_action.py --action switch --host ff-baremetal
    scripts/guard_action.py --action install-baremetal --host ff-baremetal --disk /dev/nvme0n1
    scripts/guard_action.py --action switch --host ff-baremetal --json

Exit codes:
    0  — action is approved
    1  — action is refused
    2  — internal error or malformed approval
"""

from __future__ import annotations

import argparse
import json
import os
import sys
from datetime import datetime, timezone
from pathlib import Path

REPO_ROOT = Path(__file__).resolve().parent.parent
APPROVALS_DIR = REPO_ROOT / ".local-approvals"

# Safety levels for documentation and reporting.
SAFE_VM = "SAFE_VM"
SAFE_INSPECT = "SAFE_INSPECT"
DRY_RUN_ONLY = "DRY_RUN_ONLY"
HOST_SWITCH_GUARDED = "HOST_SWITCH_GUARDED"
DISK_DESTRUCTIVE_BLOCKED = "DISK_DESTRUCTIVE_BLOCKED"

ACTION_REGISTRY = {
    "build-vm": SAFE_VM,
    "run-vm": SAFE_VM,
    "run-vm-nested": SAFE_VM,
    "run-vm-ssh": SAFE_VM,
    "run-vm-headless": SAFE_VM,
    "try-vm": SAFE_VM,
    "try-vm-start": SAFE_VM,
    "try-vm-status": SAFE_VM,
    "try-vm-stop": SAFE_VM,
    "try-vm-reset": SAFE_VM,
    "vm-persistent-create": SAFE_VM,
    "vm-persistent-start": SAFE_VM,
    "vm-persistent-stop": SAFE_VM,
    "vm-persistent-rebuild": SAFE_VM,
    "vm-persistent-delete": SAFE_VM,
    "vm-persistent-status": SAFE_VM,
    "test-vm-smoke": SAFE_VM,
    "test-fast": SAFE_VM,
    "test-vm-boot": SAFE_VM,
    "test-all": SAFE_VM,
    "docs-portal": SAFE_VM,
    "update-lock": DRY_RUN_ONLY,
    "update-check": DRY_RUN_ONLY,
    "update-build-vm": SAFE_VM,
    "update-test-vm": SAFE_VM,
    "update-promote": DRY_RUN_ONLY,
    "build-host-dry-run": DRY_RUN_ONLY,
    "eval-host": DRY_RUN_ONLY,
    "safety-check": SAFE_INSPECT,
    "migration-readiness": SAFE_INSPECT,
    "switch": HOST_SWITCH_GUARDED,
    "switch-host": HOST_SWITCH_GUARDED,
    "install": DISK_DESTRUCTIVE_BLOCKED,
    "install-baremetal": DISK_DESTRUCTIVE_BLOCKED,
    "format-disk": DISK_DESTRUCTIVE_BLOCKED,
}

DANGEROUS_LEVELS = {HOST_SWITCH_GUARDED, DISK_DESTRUCTIVE_BLOCKED}


def now_utc() -> datetime:
    return datetime.now(timezone.utc)


def parse_iso(value: str) -> datetime:
    # Accept trailing Z or +00:00.
    value = value.replace("Z", "+00:00")
    return datetime.fromisoformat(value)


def is_expired(expires: str | None, no_expiry: bool) -> bool:
    if no_expiry:
        return False
    if not expires:
        return True
    try:
        return now_utc() > parse_iso(expires)
    except ValueError:
        return True


def approval_files() -> list[Path]:
    if not APPROVALS_DIR.exists():
        return []
    files = []
    for p in APPROVALS_DIR.iterdir():
        if p.is_file() and p.suffix in (".yaml", ".yml", ".json"):
            files.append(p)
    return files


def load_approval(path: Path) -> dict | None:
    text = path.read_text(encoding="utf-8")
    if path.suffix == ".json":
        try:
            return json.loads(text)
        except json.JSONDecodeError:
            return None
    # Minimal YAML parser; do not add a dependency.
    data: dict[str, str | bool] = {}
    for line in text.splitlines():
        line = line.rstrip()
        if not line or line.startswith("#"):
            continue
        if ":" not in line:
            continue
        key, _, value = line.partition(":")
        key = key.strip()
        value = value.strip().strip('"').strip("'")
        if value.lower() in ("true", "false"):
            data[key] = value.lower() == "true"
        else:
            data[key] = value
    return data


def approval_matches(data: dict, action: str, host: str, disk: str | None) -> bool:
    if data.get("action") != action:
        return False
    if data.get("host") != host:
        return False
    if action in ("format-disk", "install", "install-baremetal"):
        expected_disk = disk or ""
        if data.get("disk") != expected_disk:
            return False
    return True


def find_approval(action: str, host: str, disk: str | None) -> tuple[dict | None, Path | None]:
    for path in approval_files():
        data = load_approval(path)
        if not data:
            continue
        if approval_matches(data, action, host, disk):
            return data, path
    return None, None


def action_level(action: str) -> str | None:
    return ACTION_REGISTRY.get(action)


def is_guarded(action: str) -> bool:
    return action_level(action) in DANGEROUS_LEVELS


def hostname_default() -> str:
    return os.uname().nodename


def refusal_message(action: str, host: str, disk: str | None, reason: str) -> str:
    lines = [
        "",
        "ERROR: This action is guarded and refused by default.",
        "",
        f"Action: {action}",
        f"Host:   {host}",
    ]
    if disk:
        lines.append(f"Disk:   {disk}")
    lines.append("")
    lines.append(f"Reason: {reason}")
    lines.append("")
    lines.append("Why: Activating this NixOS configuration on bare metal or formatting disks")
    lines.append("can destroy data. This repository is designed to be safe to clone and build")
    lines.append("in a KVM VM without risking the host.")
    lines.append("")
    lines.append("Safe alternatives:")
    lines.append("  make build-vm                build the KVM demo VM")
    lines.append("  make try-vm                  create, start, and status the persistent VM")
    lines.append("  lennert-doctor               inspect host health")
    lines.append("  lennert-hw-scan              inspect hardware compatibility")
    lines.append("  lennert-migration-readiness  check migration readiness")
    lines.append("  make safety-check            run safety policy check")
    lines.append("")
    lines.append("To proceed past this guard, create a scoped approval file under:")
    lines.append(f"  {APPROVALS_DIR}/")
    lines.append("")
    lines.append("See docs/INSTALL_SAFETY.md and docs/assets/approval-template.yaml.example.")
    lines.append("")
    return "\n".join(lines)


def result_dict(
    action: str,
    host: str,
    disk: str | None,
    approved: bool,
    reason: str,
    approval_file: Path | None = None,
) -> dict:
    return {
        "action": action,
        "host": host,
        "disk": disk,
        "approved": approved,
        "reason": reason,
        "approval_file": str(approval_file) if approval_file else None,
        "safety_level": action_level(action),
        "timestamp": now_utc().isoformat(),
    }


def check_approval(action: str, host: str, disk: str | None) -> tuple[bool, str, Path | None]:
    if not is_guarded(action):
        return True, "action is not guarded", None

    data, path = find_approval(action, host, disk)
    if data is None:
        return False, "no matching approval file found", None

    expires = data.get("expires")
    no_expiry = bool(data.get("no_expiry", False))
    if is_expired(expires, no_expiry):
        return False, f"approval expired ({expires or 'no expiry set'})", path

    return True, "approval file valid", path


def main(argv: list[str] | None = None) -> int:
    parser = argparse.ArgumentParser(description="Repo-controlled safety guard for dangerous actions.")
    parser.add_argument("--action", required=True, help="Makefile target / action name")
    parser.add_argument("--host", default=hostname_default(), help="Target hostname")
    parser.add_argument("--disk", default=None, help="Target disk label (for disk-destructive actions)")
    parser.add_argument("--json", action="store_true", help="Output JSON")
    args = parser.parse_args(argv)

    action = args.action
    host = args.host
    disk = args.disk

    if action not in ACTION_REGISTRY:
        reason = f"unknown action '{action}'"
        if args.json:
            print(json.dumps(result_dict(action, host, disk, False, reason), indent=2))
        else:
            print(refusal_message(action, host, disk, reason), file=sys.stderr)
        return 1

    approved, reason, path = check_approval(action, host, disk)
    result = result_dict(action, host, disk, approved, reason, path)

    if args.json:
        print(json.dumps(result, indent=2))
        return 0 if approved else 1

    if approved:
        print(f"APPROVED: {action} on {host}" + (f" (disk {disk})" if disk else ""))
        if path:
            print(f"Approval file: {path}")
        return 0

    print(refusal_message(action, host, disk, reason), file=sys.stderr)
    return 1


if __name__ == "__main__":
    sys.exit(main())
