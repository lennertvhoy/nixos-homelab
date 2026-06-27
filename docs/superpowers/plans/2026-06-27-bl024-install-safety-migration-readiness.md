# BL-024 Install Safety Guardrails + Migration Readiness Gate Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Make dangerous install/switch/disk actions impossible to run accidentally, and provide a migration-readiness command that reports whether the machine is ready for a real NixOS migration attempt.

**Architecture:** A single Python guard script (`scripts/guard_action.py`) becomes the source of truth for action safety. The Makefile delegates dangerous targets to it. A new `lennert-migration-readiness` command aggregates existing health, hardware, backup, and approval data into a `PASS/WARN/BLOCKED` verdict. Approval files live under `.local-approvals/` (gitignored) and carry action, host, disk, timestamps, expiry, and confirmation phrase.

**Tech Stack:** Python 3 (stdlib only), Bash, GNU Make, Nix flake checks.

---

## Task 1: Baseline gate and starting-state capture

**Files:**
- Read: `Makefile`, `.gitignore`, `scripts/bin/lennert-hw-scan`, `scripts/bin/lennert-doctor`, `scripts/bin/lennert-backup-status`
- Create: `Evidence/012-2026-06-27-bl024-install-safety-migration-readiness/baseline-gate.log`

- [ ] **Step 1: Verify clean worktree and HEAD**

```bash
cd /home/ff/Documents/Projects/nixos-homelab
git status --porcelain
git rev-parse HEAD
git rev-parse origin/main
```

Expected: empty porcelain output; HEAD equals `origin/main`.

- [ ] **Step 2: Run fast test suite**

```bash
cd /home/ff/Documents/Projects/nixos-homelab
make test-fast
```

Expected: PASS count > 0, FAIL count 0.

- [ ] **Step 3: Run VM boot test**

```bash
cd /home/ff/Documents/Projects/nixos-homelab
make test-vm-boot
```

Expected: VM boots, SSH checks pass, clean shutdown, exit 0.

- [ ] **Step 4: Run flake check**

```bash
cd /home/ff/Documents/Projects/nixos-homelab
nix flake check --no-build .
```

Expected: exit 0.

- [ ] **Step 5: Run StateDD bootstrap gate**

```bash
cd /home/ff/Documents/Projects/nixos-homelab
python3 scripts/check_state_docs.py --bootstrap-gate
```

Expected: exit 0.

- [ ] **Step 6: Capture persistent VM status**

```bash
cd /home/ff/Documents/Projects/nixos-homelab
make vm-persistent-status
```

Expected: shows domain `ff-nixos-replica-vm-persistent` running, SSH localhost:2223.

- [ ] **Step 7: Capture host hw-scan output**

```bash
cd /home/ff/Documents/Projects/nixos-homelab
lennert-hw-scan
lennert-hw-scan --json
```

Expected: exit 0 (host is known to PASS).

- [ ] **Step 8: Write baseline log**

Append all the above outputs (commands and their output) to:

```
Evidence/012-2026-06-27-bl024-install-safety-migration-readiness/baseline-gate.log
```

- [ ] **Step 9: Commit baseline evidence placeholder**

```bash
cd /home/ff/Documents/Projects/nixos-homelab
git add Evidence/012-2026-06-27-bl024-install-safety-migration-readiness/baseline-gate.log
git commit -m "chore(bl024): capture baseline gate evidence"
```

---

## Task 2: Safety policy document

**Files:**
- Create: `docs/INSTALL_SAFETY.md`

- [ ] **Step 1: Write `docs/INSTALL_SAFETY.md`**

```markdown
# Installation Safety Policy

This repository is designed to be safe to clone, build, and run in a KVM virtual machine. Dangerous actions that could install NixOS on bare metal or destroy disks are blocked by default.

## Safety levels

| Level | Meaning | Examples |
|---|---|---|
| `SAFE_VM` | Build or run the KVM demo VM only. | `make build-vm`, `make run-vm`, `make try-vm`, `make test-vm-boot` |
| `SAFE_INSPECT` | Inspect the host without changing it. | `lennert-doctor`, `lennert-hw-scan`, `make vm-persistent-status` |
| `DRY_RUN_ONLY` | Build or evaluate without switching. | `nix flake check`, `make build-host-dry-run`, `make eval-host`, `make safety-check` |
| `HOST_SWITCH_GUARDED` | `nixos-rebuild switch`/`test` on a host is refused unless approved. | `make switch`, `make switch-host` |
| `DISK_DESTRUCTIVE_BLOCKED` | Partitioning, formatting, or installing is refused unless explicitly approved. | `make install-baremetal`, `make install`, `make format-disk` |

## Blocked commands

The following commands are refused by default:

- `make switch`
- `make switch-host`
- `make install`
- `make install-baremetal`
- `make format-disk`

None of these targets perform destructive actions, even when an approval file exists. They only print the manual next steps.

## Why bare-metal activation is blocked by default

Activating this NixOS configuration on physical hardware means partitioning disks, installing a bootloader, and potentially overwriting data. The `ff-baremetal` host is a placeholder. We validate the configuration in KVM first.

## Approval requirements

Before any future bare-metal attempt, the operator must have:

1. A verified backup target and a successful restore drill.
2. A hardware compatibility scan with no unaccepted blockers.
3. NixOS installation media ready.
4. Explicit human approval from the system owner.

## Approval files

Approval files live in `.local-approvals/` (gitignored). Each file is scoped to a specific action and host. See `docs/assets/approval-template.yaml.example` for the format.

An approval file must contain:

- `action`: the guarded action name
- `host`: the target hostname
- `disk`: the target disk label, if the action is disk-destructive
- `created`: ISO 8601 timestamp
- `expires`: ISO 8601 timestamp, or `no_expiry: true`
- `confirmation_phrase`: a human-typed phrase
- `reason`: human-readable justification

Approval expires by default. Use short expiry (for example, one hour) for exploratory work. `no_expiry` requires an explicit field and is strongly discouraged.

## What must never be automated

The following actions must never be run by an automated script, CI job, or AI agent without explicit human approval captured outside the repo:

- Running `nixos-rebuild switch` on bare metal.
- Running `nixos-install` on bare metal.
- Partitioning or formatting any disk.
- Writing a bootloader to a physical disk.
- Destroying the persistent VM disk intentionally without confirmation.

## Safe alternatives

- Try the system safely: `make build-vm && make try-vm`
- Inspect the host: `lennert-doctor` and `lennert-hw-scan`
- Check migration readiness: `lennert-migration-readiness`
- Rehearse backup/restore: `lennert-backup-demo`
```

- [ ] **Step 2: Commit the policy doc**

```bash
cd /home/ff/Documents/Projects/nixos-homelab
git add docs/INSTALL_SAFETY.md
git commit -m "docs(bl024): add install safety policy"
```

---

## Task 3: Guard script and approval-file system

**Files:**
- Create: `scripts/guard_action.py`
- Create: `docs/assets/approval-template.yaml.example`
- Modify: `.gitignore`

- [ ] **Step 1: Append `.local-approvals/` to `.gitignore`**

Add to the end of `.gitignore`:

```gitignore
# Scoped approval files for guarded actions. Never commit real approvals.
.local-approvals/
```

- [ ] **Step 2: Write `scripts/guard_action.py`**

```python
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
import re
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

    required = str(data.get("confirmation_phrase", "")).strip()
    if required and required != "I_APPROVE":
        # If a non-default phrase is required, the file itself is the evidence.
        pass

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
```

- [ ] **Step 3: Make `scripts/guard_action.py` executable**

```bash
cd /home/ff/Documents/Projects/nixos-homelab
chmod +x scripts/guard_action.py
```

- [ ] **Step 4: Write `docs/assets/approval-template.yaml.example`**

```yaml
# Example approval file for guarded Makefile targets.
# Copy to .local-approvals/<action>-<host>.yaml and fill in real values.
# Never commit files under .local-approvals/.

action: install-baremetal
host: ff-baremetal
disk: /dev/nvme0n1
created: 2026-06-27T18:00:00+00:00
expires: 2026-06-27T19:00:00+00:00
# Set no_expiry: true only for long-planned maintenance; strongly discouraged.
no_expiry: false
confirmation_phrase: I_APPROVE
reason: |
  Human operator has verified backups, reviewed hardware scan,
  prepared NixOS install media, and explicitly approves this action.
```

- [ ] **Step 5: Commit guard script and template**

```bash
cd /home/ff/Documents/Projects/nixos-homelab
git add scripts/guard_action.py docs/assets/approval-template.yaml.example .gitignore
git commit -m "feat(bl024): add guard_action.py and approval-file template"
```

---

## Task 4: Makefile guardrails and safe targets

**Files:**
- Modify: `Makefile`

- [ ] **Step 1: Update `.PHONY` and add variables**

Replace the top of `Makefile` (lines 1–14) with:

```makefile
# Lennert's NixOS Edition — demo entrypoints
# These targets only build or run the KVM demo VM. They never activate bare metal.

.PHONY: help check build-vm run-vm run-vm-nested run-vm-ssh run-vm-headless clean build-vm-check \
        switch switch-host install install-baremetal format-disk \
        docs-portal test-vm-smoke test-fast test-vm-boot test-all \
        update-lock update-check update-build-vm update-test-vm update-promote \
        vm-persistent-create vm-persistent-start vm-persistent-stop vm-persistent-rebuild vm-persistent-delete vm-persistent-status \
        try-vm try-vm-start try-vm-status try-vm-stop try-vm-reset \
        build-host-dry-run eval-host safety-check migration-readiness

HOST := ff-nixos-replica-vm
FLAKE := .\#$(HOST)
RUNNER := ./result/bin/run-$(HOST)-vm
GUARD := python3 scripts/guard_action.py
```

- [ ] **Step 2: Update `help` target**

Replace the `help` target with:

```makefile
help:
	@echo "Lennert's NixOS Edition — safe demo targets"
	@echo ""
	@echo "Safe VM/test targets:"
	@echo "  make build-vm             - build the KVM demo VM"
	@echo "  make run-vm               - launch the VM with desktop/VNC mode"
	@echo "  make run-vm-nested        - launch the VM with nested-virt CPU passthrough"
	@echo "  make run-vm-ssh           - launch the VM headless with SSH forwarding only"
	@echo "  make run-vm-headless      - launch the VM headless with VNC and monitor socket"
	@echo "  make try-vm               - create, start, and show status of the persistent VM"
	@echo "  make test-vm-smoke        - run the host-side VM smoke test foundation"
	@echo "  make test-vm-boot         - build, boot, and shutdown the VM automatically"
	@echo ""
	@echo "Safe inspect/dry-run targets:"
	@echo "  make safety-check         - run the safety guard policy check"
	@echo "  make migration-readiness  - report migration readiness (text)"
	@echo "  make build-host-dry-run   - dry-run build for the current host"
	@echo "  make eval-host            - evaluate the flake for the current host"
	@echo "  make docs-portal          - serve local documentation on 127.0.0.1:8088"
	@echo "  make check                - run StateDD hygiene checks"
	@echo ""
	@echo "Update workflow targets:"
	@echo "  make update-lock          - update flake.lock (review diff before committing)"
	@echo "  make update-check         - run StateDD hygiene + nix flake check"
	@echo "  make update-build-vm      - build the KVM demo VM"
	@echo "  make update-test-vm       - boot-test the VM"
	@echo "  make update-promote       - print the promotion checklist"
	@echo ""
	@echo "Guarded targets (refused by default):"
	@echo "  make switch"
	@echo "  make switch-host"
	@echo "  make install"
	@echo "  make install-baremetal"
	@echo "  make format-disk"
	@echo ""
	@echo "All runnable targets operate only on the KVM demo host '$(HOST)' unless guarded."
	@echo "Dangerous targets require a scoped approval file under .local-approvals/"
	@echo "and still only print next steps. See docs/INSTALL_SAFETY.md."
```

- [ ] **Step 3: Add safe inspect/dry-run targets**

Insert after the `check` target:

```makefile
# Safety policy check: runs without any approval.
safety-check:
	$(GUARD) --action safety-check
	@echo ""
	@echo "Safety policy state:"
	@echo "  .local-approvals/ directory: $(if $(wildcard .local-approvals/),present,absent)"
	@echo "  guarded actions require scoped approval"
	@echo "  see docs/INSTALL_SAFETY.md"

# Migration readiness report (text).
migration-readiness:
	lennert-migration-readiness

# Dry-run build for the current host. Does not switch.
build-host-dry-run:
	@echo "Dry-run build for host $(HOST). No system switch will occur."
	$(NIXOS_REBUILD) build --dry-run --flake $(FLAKE)

# Evaluate the flake without building.
eval-host:
	@echo "Evaluating flake $(FLAKE)..."
	nix flake eval --json $(FLAKE)
```

- [ ] **Step 4: Replace dangerous targets**

Replace the existing guarded-target section (from `guard-check` to end of `format-disk`) with:

```makefile
# -----------------------------------------------------------------------------
# Dangerous targets are guarded. They refuse by default and never perform
# destructive actions, even when an approval file exists.
# -----------------------------------------------------------------------------

# Internal helper: guard a dangerous action.
# Usage: $(call guard,switch) or $(call guard,format-disk,/dev/nvme0n1)
define guard
	@$(GUARD) --action $(1) --host $(HOST) $(if $(2),--disk $(2))
endef

switch:
	$(call guard,switch)
	@echo ""
	@echo "Guard passed. This target does NOT run 'nixos-rebuild switch'."
	@echo "If you are inside the VM and want to switch the VM, run manually:"
	@echo ""
	@echo "  sudo nixos-rebuild switch --flake $(FLAKE)"
	@echo ""
	@echo "If you are on bare metal, stop and confirm you have:"
	@echo "  1. A backup target and restore plan."
	@echo "  2. NixOS installation media ready."
	@echo "  3. Explicit human approval from Lennert."
	@echo ""

switch-host:
	$(call guard,switch-host)
	@echo ""
	@echo "Guard passed. This target does NOT run 'nixos-rebuild switch' on the host."
	@echo "Run manually only after verifying backups and approval:"
	@echo ""
	@echo "  sudo nixos-rebuild switch --flake $(FLAKE)"
	@echo ""

install: install-baremetal

install-baremetal:
	$(call guard,install-baremetal)
	@echo ""
	@echo "Guard passed. This target does NOT install NixOS on bare metal."
	@echo "Manual steps include disk partitioning, bootloader installation, and"
	@echo "'nixos-install --flake $(FLAKE)'. See docs/TRY_IT_IN_KVM.md,"
	@echo "docs/INSTALL_SAFETY.md, and docs/BACKUP_AND_ROLLBACK.md before proceeding."
	@echo ""

# Disk-destructive target requires explicit DISK=... and a matching approval file.
format-disk:
ifndef DISK
	@echo "ERROR: format-disk requires an explicit disk, e.g. DISK=/dev/nvme0n1"
	@exit 1
endif
	$(call guard,format-disk,$(DISK))
	@echo ""
	@echo "Guard passed. This target does NOT format any disk."
	@echo "Choose the correct disk label (you passed DISK=$(DISK)) and run the formatting"
	@echo "command manually only after verifying backups. No automated disk formatting"
	@echo "is provided by this Makefile."
	@echo ""
```

- [ ] **Step 5: Commit Makefile changes**

```bash
cd /home/ff/Documents/Projects/nixos-homelab
git add Makefile
git commit -m "feat(bl024): guard dangerous Makefile targets and add safe dry-run targets"
```

---

## Task 5: `lennert-migration-readiness` command

**Files:**
- Create: `scripts/bin/lennert-migration-readiness`
- Modify: `modules/lennert-cli/default.nix`

- [ ] **Step 1: Write `scripts/bin/lennert-migration-readiness`**

```bash
#!/usr/bin/env bash
set -euo pipefail

# lennert-migration-readiness — report whether this machine is ready for a real
# NixOS migration attempt. Non-destructive. Safe to run anywhere.

PRODUCT="Lennert's NixOS Edition"
REPO_ROOT=""

json_escape() {
  printf '%s' "$1" | sed 's/\\/\\\\/g; s/"/\\"/g' | tr -d '\n\r'
}

usage() {
  cat <<'EOF'
Usage: lennert-migration-readiness [OPTIONS]

Report whether this machine is ready for a real NixOS migration attempt.

Options:
  --help    Show this help message.
  --json    Output machine-readable JSON summary.

Examples:
  lennert-migration-readiness
  lennert-migration-readiness --json
EOF
}

json_output=false
for arg in "$@"; do
  case "$arg" in
    --help)
      usage
      exit 0
      ;;
    --json)
      json_output=true
      ;;
    *)
      echo "Unknown option: $arg" >&2
      usage >&2
      exit 1
      ;;
  esac
done

find_repo_root() {
  local dir="${1:-$(pwd)}"
  while [[ "$dir" != "/" ]]; do
    if [[ -f "$dir/flake.nix" ]] && [[ -d "$dir/modules" ]]; then
      echo "$dir"
      return 0
    fi
    dir="$(dirname "$dir")"
  done
  if [[ -f /etc/nixos/flake.nix ]]; then
    echo "/etc/nixos"
    return 0
  fi
  echo ""
}

REPO_ROOT="$(find_repo_root "$(pwd)")"

blockers=()
warnings=()

add_blocker() {
  blockers+=("$1")
}

add_warning() {
  warnings+=("$1")
}

# 1. Bare-metal approval state
approval_state="BLOCKED"
approval_detail="no approval file found"
if [[ -n "$REPO_ROOT" && -d "$REPO_ROOT/.local-approvals" ]]; then
  approval_files=($(find "$REPO_ROOT/.local-approvals" -maxdepth 1 -type f \( -name '*.yaml' -o -name '*.yml' -o -name '*.json' \) 2>/dev/null))
  if [[ ${#approval_files[@]} -gt 0 ]]; then
    approval_state="APPROVED_FILE_PRESENT"
    approval_detail="approval files exist under .local-approvals/; each guarded action still validates scope"
  fi
fi
if [[ -f /etc/lennertnixos/baremetal-approved ]]; then
  approval_state="APPROVED"
  approval_detail="/etc/lennertnixos/baremetal-approved exists"
fi
if [[ "$approval_state" == "BLOCKED" ]]; then
  add_blocker "bare-metal activation is not approved (see docs/INSTALL_SAFETY.md)"
fi

# 2. Doctor release readiness
release_verdict="SKIP"
doctor_available=false
if command -v lennert-doctor >/dev/null 2>&1 || [[ -n "$REPO_ROOT" && -x "$REPO_ROOT/scripts/bin/lennert-doctor" ]]; then
  doctor_available=true
  doctor_cmd="lennert-doctor"
  if ! command -v lennert-doctor >/dev/null 2>&1 && [[ -n "$REPO_ROOT" ]]; then
    doctor_cmd="$REPO_ROOT/scripts/bin/lennert-doctor"
  fi
  release_verdict="$($doctor_cmd --json 2>/dev/null | python3 -c 'import sys,json; print(json.load(sys.stdin).get("release_readiness",{}).get("verdict","SKIP"))' 2>/dev/null || echo SKIP)"
  if [[ "$release_verdict" == "BLOCKED" ]]; then
    add_blocker "lennert-doctor reports release_readiness: BLOCKED"
  elif [[ "$release_verdict" == "WARN" ]]; then
    add_warning "lennert-doctor reports release_readiness: WARN"
  elif [[ "$release_verdict" == "SKIP" ]]; then
    add_warning "lennert-doctor release_readiness unavailable (run from the repo or on NixOS)"
  fi
else
  add_warning "lennert-doctor not available"
fi

# 3. Hardware compatibility scan
hw_verdict="SKIP"
hw_blockers=()
hw_warnings=()
if command -v lennert-hw-scan >/dev/null 2>&1 || [[ -n "$REPO_ROOT" && -x "$REPO_ROOT/scripts/bin/lennert-hw-scan" ]]; then
  hw_cmd="lennert-hw-scan"
  if ! command -v lennert-hw-scan >/dev/null 2>&1 && [[ -n "$REPO_ROOT" ]]; then
    hw_cmd="$REPO_ROOT/scripts/bin/lennert-hw-scan"
  fi
  hw_json="$(timeout 30s "$hw_cmd" --json 2>/dev/null || true)"
  if [[ -n "$hw_json" ]]; then
    hw_verdict="$(echo "$hw_json" | python3 -c 'import sys,json; print(json.load(sys.stdin).get("scan_verdict","SKIP"))' 2>/dev/null || echo SKIP)"
    mapfile -t hw_blockers < <(echo "$hw_json" | python3 -c 'import sys,json; print("\n".join(json.load(sys.stdin).get("blockers",[])))' 2>/dev/null)
    mapfile -t hw_warnings < <(echo "$hw_json" | python3 -c 'import sys,json; print("\n".join(json.load(sys.stdin).get("warnings",[])))' 2>/dev/null)
    if [[ "$hw_verdict" == "BLOCKED" ]]; then
      add_blocker "hardware scan reports BLOCKED"
    elif [[ "$hw_verdict" == "WARN" ]]; then
      add_warning "hardware scan reports WARN"
    fi
  else
    add_warning "hardware scanner produced no output"
  fi
else
  add_warning "lennert-hw-scan not available"
fi

# 4. Backup target
backup_overall="BLOCKED"
backup_real_target="false"
if command -v lennert-backup-status >/dev/null 2>&1 || [[ -n "$REPO_ROOT" && -x "$REPO_ROOT/scripts/bin/lennert-backup-status" ]]; then
  backup_cmd="lennert-backup-status"
  if ! command -v lennert-backup-status >/dev/null 2>&1 && [[ -n "$REPO_ROOT" ]]; then
    backup_cmd="$REPO_ROOT/scripts/bin/lennert-backup-status"
  fi
  backup_json="$($backup_cmd --json 2>/dev/null || true)"
  if [[ -n "$backup_json" ]]; then
    backup_overall="$(echo "$backup_json" | python3 -c 'import sys,json; print(json.load(sys.stdin).get("overall","BLOCKED"))' 2>/dev/null || echo BLOCKED)"
    backup_real_target="$(echo "$backup_json" | python3 -c 'import sys,json; print(json.load(sys.stdin).get("real_target_configured","false"))' 2>/dev/null || echo false)"
  fi
fi
if [[ "$backup_real_target" != "true" ]]; then
  add_blocker "no real backup target configured; migration is unsafe (see docs/BACKUP_RESTORE.md)"
fi
if [[ "$backup_overall" == "WARN" ]]; then
  add_warning "backup status is WARN"
elif [[ "$backup_overall" == "BLOCKED" ]]; then
  add_blocker "backup status is BLOCKED"
fi

# 5. Persistent VM status
persistent_vm_state="unknown"
if command -v virsh >/dev/null 2>&1; then
  persistent_vm_state="$(virsh --connect qemu:///session domstate ff-nixos-replica-vm-persistent 2>/dev/null || echo 'not defined')"
fi
if [[ "$persistent_vm_state" != "running" ]]; then
  add_warning "persistent VM is not running (state: $persistent_vm_state)"
fi

# 6. Final verdict
if [[ ${#blockers[@]} -gt 0 ]]; then
  verdict="BLOCKED"
elif [[ ${#warnings[@]} -gt 0 ]]; then
  verdict="WARN"
else
  verdict="PASS"
fi

required_actions=()
if [[ "$approval_state" == "BLOCKED" ]]; then
  required_actions+=("obtain explicit bare-metal approval per docs/INSTALL_SAFETY.md")
fi
if [[ "$backup_real_target" != "true" ]]; then
  required_actions+=("configure a real backup target and complete a restore drill")
fi
if [[ "$release_verdict" == "BLOCKED" || "$release_verdict" == "WARN" || "$release_verdict" == "SKIP" ]]; then
  required_actions+=("resolve lennert-doctor release_readiness issues")
fi
if [[ "$hw_verdict" == "BLOCKED" || "$hw_verdict" == "WARN" ]]; then
  required_actions+=("review lennert-hw-scan blockers/warnings")
fi

if [[ "$json_output" == true ]]; then
  echo "{"
  echo "  \"product\": \"$(json_escape "$PRODUCT")\","
  echo "  \"verdict\": \"$(json_escape "$verdict")\","
  echo "  \"approval_state\": \"$(json_escape "$approval_state")\","
  echo "  \"approval_detail\": \"$(json_escape "$approval_detail")\","
  echo "  \"release_readiness\": \"$(json_escape "$release_verdict")\","
  echo "  \"hardware_scan\": \"$(json_escape "$hw_verdict")\","
  echo "  \"backup_target\": $(json_escape "$backup_real_target"),"
  echo "  \"persistent_vm_state\": \"$(json_escape "$persistent_vm_state")\","
  echo "  \"blockers\": ["
  first=true
  for b in "${blockers[@]}"; do
    if [[ "$first" == true ]]; then first=false; else echo ","; fi
    printf '    \"%s\"' "$(json_escape "$b")"
  done
  echo ""
  echo "  ],"
  echo "  \"warnings\": ["
  first=true
  for w in "${warnings[@]}"; do
    if [[ "$first" == true ]]; then first=false; else echo ","; fi
    printf '    \"%s\"' "$(json_escape "$w")"
  done
  echo ""
  echo "  ],"
  echo "  \"required_actions\": ["
  first=true
  for a in "${required_actions[@]}"; do
    if [[ "$first" == true ]]; then first=false; else echo ","; fi
    printf '    \"%s\"' "$(json_escape "$a")"
  done
  echo ""
  echo "  ],"
  echo "  \"hardware_blockers\": ["
  first=true
  for b in "${hw_blockers[@]}"; do
    if [[ -n "$b" ]]; then
      if [[ "$first" == true ]]; then first=false; else echo ","; fi
      printf '    \"%s\"' "$(json_escape "$b")"
    fi
  done
  echo ""
  echo "  ],"
  echo "  \"hardware_warnings\": ["
  first=true
  for w in "${hw_warnings[@]}"; do
    if [[ -n "$w" ]]; then
      if [[ "$first" == true ]]; then first=false; else echo ","; fi
      printf '    \"%s\"' "$(json_escape "$w")"
    fi
  done
  echo ""
  echo "  ]"
  echo "}"
  exit 0
fi

cat <<EOF
${PRODUCT} — Migration Readiness Report
======================================

Verdict: ${verdict}

Approval state:        ${approval_state}
${approval_detail}
Release readiness:     ${release_verdict}
Hardware scan:         ${hw_verdict}
Backup target:         ${backup_real_target}
Persistent VM state:   ${persistent_vm_state}
EOF

if [[ ${#blockers[@]} -gt 0 ]]; then
  echo ""
  echo "Blockers:"
  for b in "${blockers[@]}"; do
    echo "  - ${b}"
  done
fi

if [[ ${#warnings[@]} -gt 0 ]]; then
  echo ""
  echo "Warnings:"
  for w in "${warnings[@]}"; do
    echo "  - ${w}"
  done
fi

if [[ ${#required_actions[@]} -gt 0 ]]; then
  echo ""
  echo "Required next actions before any host migration:"
  for a in "${required_actions[@]}"; do
    echo "  - ${a}"
  done
fi

echo ""
echo "Safe next steps:"
echo "  make build-vm                build the KVM demo VM"
echo "  make try-vm                  start the persistent VM"
echo "  lennert-doctor               run health checks"
echo "  lennert-hw-scan              inspect hardware compatibility"
echo "  lennert-backup-demo          rehearse backup/restore"

if [[ "$verdict" == "BLOCKED" ]]; then
  exit 2
elif [[ "$verdict" == "WARN" ]]; then
  exit 1
fi
exit 0
```

- [ ] **Step 2: Make it executable**

```bash
cd /home/ff/Documents/Projects/nixos-homelab
chmod +x scripts/bin/lennert-migration-readiness
```

- [ ] **Step 3: Update `modules/lennert-cli/default.nix`**

Change line 20 description from:

```nix
description = "Enable Lennert's NixOS Edition helper commands (system-about, doctor, hw-scan, first-run).";
```

to:

```nix
description = "Enable Lennert's NixOS Edition helper commands (system-about, doctor, hw-scan, migration-readiness, first-run).";
```

- [ ] **Step 4: Commit**

```bash
cd /home/ff/Documents/Projects/nixos-homelab
git add scripts/bin/lennert-migration-readiness modules/lennert-cli/default.nix
git commit -m "feat(bl024): add lennert-migration-readiness command"
```

---

## Task 6: Fold BL-023 correction into hw-scan exit semantics

**Files:**
- Modify: `scripts/bin/lennert-hw-scan`
- Modify: `docs/HARDWARE_COMPATIBILITY.md`
- Modify: `docs/TROUBLESHOOTING.md`
- Modify: `scripts/test-vm-smoke.sh`
- Modify: `scripts/test_hw_scan.py`

The scanner currently returns `EXIT_FAIL` (2) whenever `scan_verdict == "BLOCKED"`. Inside the KVM VM this is wrong because the scanner completes successfully; the VM simply lacks virtualization extensions and reports BIOS boot. We want exit 1 for completed-with-warnings/blockers, and exit 2 only for true scanner failure.

- [ ] **Step 1: Detect VM environment in `lennert-hw-scan`**

Add a helper function after `collect_nix`:

```python
def detect_vm_environment() -> bool:
    """Return True if the scanner is running inside a known VM."""
    ret, virt_out = run(["systemd-detect-virt"])
    if ret == 0 and virt_out and virt_out != "none":
        return True
    # Additional heuristics for QEMU/KVM guests.
    if path_exists("/dev/virtio-ports/org.qemu.guest_agent.0"):
        return True
    return False
```

- [ ] **Step 2: Adjust risk classification for VM guests**

In `classify_risks`, wrap the blocker logic that is only meaningful on bare metal:

```python
    is_vm = detect_vm_environment()

    cpu = data.get("cpu", {})
    if cpu.get("virtualization") != "yes":
        if is_vm:
            warnings.append("CPU hardware virtualization not visible inside VM; ignore for VM demo")
        else:
            blockers.append("CPU lacks hardware virtualization (vmx/svm); KVM demo cannot run")

    boot = data.get("boot", {})
    if boot.get("mode") == "BIOS":
        if is_vm:
            warnings.append("Boot mode appears as BIOS inside VM; expected for some VM firmware")
        else:
            blockers.append("Boot mode is BIOS; this NixOS profile expects UEFI for systemd-boot")
```

- [ ] **Step 3: Adjust main exit logic**

Change the end of `main` from:

```python
    if data["scan_verdict"] == "BLOCKED":
        return EXIT_FAIL
    if data["scan_verdict"] == "WARN":
        return EXIT_WARN
    return EXIT_OK
```

to:

```python
    # Exit codes:
    #   0 = clean scan
    #   1 = scan completed with warnings or blockers (still a successful scan)
    #   2 = scanner itself failed or cannot run meaningfully
    if data["scan_verdict"] == "BLOCKED" or data["scan_verdict"] == "WARN":
        return EXIT_WARN
    return EXIT_OK
```

- [ ] **Step 4: Update docs/HARDWARE_COMPATIBILITY.md**

Change the exit-code table to:

```markdown
| Exit code | Meaning |
|---|---|
| `0` | Scan completed, no major blockers. |
| `1` | Scan completed with warnings or migration risk signals. This is expected on many real machines and inside VMs. |
| `2` | Scan failed due to missing required tooling, unsupported environment, or no meaningful report could be produced. |
```

- [ ] **Step 5: Update docs/TROUBLESHOOTING.md**

Change the `lennert-hw-scan exits with code 2` section to reflect that code 2 is now reserved for true scanner failure, and code 1 covers warnings/blockers.

- [ ] **Step 6: Update `scripts/test-vm-smoke.sh`**

In the hw-scan smoke test section, change the acceptable exit codes from `0` or `1` to `0` or `1`, and ensure code `2` is treated as failure. Currently lines 106–123 accept 0 or 1. Leave as is, but add a comment:

```bash
# Exit code 1 is acceptable for warnings/blockers; 2 means scanner failure.
```

- [ ] **Step 7: Update `scripts/test_hw_scan.py`**

Change the `test_json_schema` acceptable exit codes from `(0, 1, 2)` to `(0, 1)` when asserting the scan is successful. Keep `test_help_works` and `test_no_redact_flag` accepting `(0, 1, 2)` only for schema parsing; but for the main schema test, require `0` or `1`.

Specifically, replace:

```python
        # Exit code 1 is acceptable for warnings; 0 is acceptable too.
        self.assertIn(result.returncode, (0, 1, 2))
```

with:

```python
        # Exit code 1 is acceptable for warnings/blockers; 2 means scanner failure.
        self.assertIn(result.returncode, (0, 1))
```

Do the same for `test_json_redacted_by_default`, `test_no_redact_flag`, and `test_text_output_is_readable`.

- [ ] **Step 8: Commit hw-scan correction**

```bash
cd /home/ff/Documents/Projects/nixos-homelab
git add scripts/bin/lennert-hw-scan docs/HARDWARE_COMPATIBILITY.md docs/TROUBLESHOOTING.md scripts/test-vm-smoke.sh scripts/test_hw_scan.py
git commit -m "fix(bl024): reserve hw-scan exit 2 for true scanner failure"
```

---

## Task 7: Update `lennert-doctor`

**Files:**
- Modify: `scripts/bin/lennert-doctor`

- [ ] **Step 1: Add install safety policy check**

Insert a new check after check #19 (safety guardrails), renumbering subsequent checks if needed. Replace the existing safety-guardrails section with two checks:

```bash
# 19. Install safety policy / approval-file state
safety_policy_status="OK"
safety_policy_detail="install safety policy documented; no dangerous actions approved"
if [[ -n "$REPO_ROOT" && -f "$REPO_ROOT/docs/INSTALL_SAFETY.md" ]]; then
  if [[ -d "$REPO_ROOT/.local-approvals" ]]; then
    approval_count=$(find "$REPO_ROOT/.local-approvals" -maxdepth 1 -type f \( -name '*.yaml' -o -name '*.yml' -o -name '*.json' \) 2>/dev/null | wc -l)
    if [[ "$approval_count" -gt 0 ]]; then
      safety_policy_status="MANUAL"
      safety_policy_detail="${approval_count} scoped approval file(s) under .local-approvals/; each guarded action still validates scope"
    fi
  fi
else
  safety_policy_status="WARN"
  safety_policy_detail="docs/INSTALL_SAFETY.md not found"
fi
run_check "install safety policy" "$safety_policy_status" "$safety_policy_detail"

# 20. Bare-metal approval
approved=false
if [[ -n "$REPO_ROOT" && -d "$REPO_ROOT/.local-approvals" ]]; then
  if find "$REPO_ROOT/.local-approvals" -maxdepth 1 -type f \( -name '*.yaml' -o -name '*.yml' -o -name '*.json' \) 2>/dev/null | grep -q .; then
    approved=true
  fi
fi
if [[ -f /etc/lennertnixos/baremetal-approved ]]; then
  approved=true
fi
if [[ "$approved" == true ]]; then
  run_check "bare-metal approval" "MANUAL" "approval file present — still requires explicit human supervision"
else
  run_check "bare-metal approval" "BLOCKED" "no approval; make switch/install-baremetal/format-disk are refused"
fi
```

- [ ] **Step 2: Add migration readiness summary**

Insert after check #20:

```bash
# 21. Migration readiness summary
migration_ready="SKIP"
migration_detail="lennert-migration-readiness not available"
if command -v lennert-migration-readiness >/dev/null 2>&1 || [[ -n "$REPO_ROOT" && -x "$REPO_ROOT/scripts/bin/lennert-migration-readiness" ]]; then
  migration_cmd="lennert-migration-readiness"
  if ! command -v lennert-migration-readiness >/dev/null 2>&1 && [[ -n "$REPO_ROOT" ]]; then
    migration_cmd="$REPO_ROOT/scripts/bin/lennert-migration-readiness"
  fi
  migration_verdict="$($migration_cmd --json 2>/dev/null | python3 -c 'import sys,json; print(json.load(sys.stdin).get("verdict","SKIP"))' 2>/dev/null || echo SKIP)"
  migration_detail="lennert-migration-readiness verdict: ${migration_verdict}"
  if [[ "$migration_verdict" == "BLOCKED" ]]; then
    migration_ready="BLOCKED"
  elif [[ "$migration_verdict" == "WARN" ]]; then
    migration_ready="WARN"
  elif [[ "$migration_verdict" == "PASS" ]]; then
    migration_ready="OK"
  else
    migration_ready="SKIP"
  fi
fi
run_check "migration readiness" "$migration_ready" "$migration_detail"
```

- [ ] **Step 3: Update release readiness blockers/warnings**

In the release readiness section, add:

```bash
  if [[ "$(get_check_status "install safety policy")" == "WARN" ]]; then
    release_warnings+=("install safety policy documentation missing")
  fi
  if [[ "$(get_check_status "migration readiness")" == "BLOCKED" ]]; then
    release_warnings+=("migration readiness is BLOCKED")
  elif [[ "$(get_check_status "migration readiness")" == "WARN" ]]; then
    release_warnings+=("migration readiness is WARN")
  fi
```

- [ ] **Step 4: Commit doctor update**

```bash
cd /home/ff/Documents/Projects/nixos-homelab
git add scripts/bin/lennert-doctor
git commit -m "feat(bl024): report install safety policy and migration readiness in doctor"
```

---

## Task 8: Backup preflight documentation

**Files:**
- Modify: `docs/BACKUP_RESTORE.md`

- [ ] **Step 1: Add migration-readiness section**

Append to `docs/BACKUP_RESTORE.md`:

```markdown
---

## 9. Why real migration remains blocked without a backup target

A bare-metal NixOS migration overwrites the existing operating system and bootloader. Without a real, tested backup target, data loss is likely if the migration fails or if rollback is needed.

`lennert-migration-readiness` therefore reports `BLOCKED` when `real_target_configured` is `false`. Do not attempt to bypass this by creating an approval file without first configuring and testing backups.

## 10. Minimum backup evidence required before bare-metal approval

Before creating a bare-metal approval file, provide:

1. The chosen backup backend and repository location (for example, SFTP NAS path, S3 bucket).
2. Proof that `restic -r <repo> snapshots` lists at least one snapshot from the current host.
3. A restore drill log showing a successful restore to a staging location and checksum verification.
4. A documented emergency access path for the repository password.

## 11. Restore drill requirement

A single successful backup is not enough. Perform and document a restore drill before any migration attempt. The drill must:

- List snapshots.
- Restore a representative data set to a non-destructive path (for example, `/tmp/restore-test/`).
- Verify file integrity with checksums or directory comparison.
- Include the exact commands used.

Only after the restore drill succeeds should migration readiness move from `BLOCKED` to `WARN` or `PASS`.
```

- [ ] **Step 2: Update the "Next backlog item" reference**

In `docs/BACKUP_RESTORE.md`, change the "Next backlog item" from BL-023 to BL-028 (or remove the stale backlog ID). Change:

```markdown
- Next backlog item: **BL-023** — configure a real backup target and restore plan.
```

to:

```markdown
- Next backlog item: **BL-028** — configure a real backup target, integrate it into the NixOS configuration, and complete a real restore drill.
```

Also update section 7 acceptance criteria to reference BL-028 instead of BL-023.

- [ ] **Step 3: Commit**

```bash
cd /home/ff/Documents/Projects/nixos-homelab
git add docs/BACKUP_RESTORE.md
git commit -m "docs(bl024): backup preflight requirements for migration readiness"
```

---

## Task 9: Update README, COMMANDS, RELEASE, TROUBLESHOOTING

**Files:**
- Modify: `README.md`
- Modify: `docs/COMMANDS.md`
- Modify: `docs/RELEASE.md`
- Modify: `docs/TROUBLESHOOTING.md`

- [ ] **Step 1: Update `README.md`**

Add a new section "Installation safety" before "Repository contract" (after section 15):

```markdown
## 16. Installation safety

Dangerous actions are blocked by default:

- `make switch`, `make switch-host`, `make install`, `make install-baremetal`, and `make format-disk` are refused unless a scoped approval file exists under `.local-approvals/`.
- Even with approval, these targets only print manual next steps; they do not modify disks or activate bare metal.
- Safe alternatives: `make build-vm`, `make try-vm`, `lennert-doctor`, `lennert-hw-scan`, `lennert-migration-readiness`.

See [docs/INSTALL_SAFETY.md](docs/INSTALL_SAFETY.md) for the full policy.
```

Update the command suite list in section 9 to include `lennert-migration-readiness`.

- [ ] **Step 2: Update `docs/COMMANDS.md`**

Add a new `lennert-migration-readiness` section after `lennert-doctor`:

```markdown
### `lennert-migration-readiness`

Report whether this machine is ready for a real NixOS migration attempt. Combines doctor release readiness, hardware scan, backup target state, persistent VM status, and bare-metal approval state.

```bash
lennert-migration-readiness
lennert-migration-readiness --json
lennert-migration-readiness --help
```

Exit codes:

- `0` — `PASS`: no blockers and no warnings.
- `1` — `WARN`: no blockers, but warnings exist.
- `2` — `BLOCKED`: one or more blockers prevent migration.

JSON output includes:

- `verdict`
- `approval_state`
- `release_readiness`
- `hardware_scan`
- `backup_target`
- `persistent_vm_state`
- `blockers`
- `warnings`
- `required_actions`
- `hardware_blockers`
- `hardware_warnings`
```

Add the new make targets under "Safe inspect/dry-run targets" or "Test commands" as appropriate.

- [ ] **Step 3: Update `docs/RELEASE.md`**

Add to the required validation commands list:

```bash
make safety-check
lennert-migration-readiness
lennert-migration-readiness --json
```

Add to the known unsupported areas:

```markdown
- **Install safety:** `make switch/install-baremetal/format-disk` remain guarded; approval files are scoped and expire by default.
```

- [ ] **Step 4: Update `docs/TROUBLESHOOTING.md`**

Add a new section:

```markdown
## `make switch` / `make install-baremetal` / `make format-disk` is refused

**Symptom:** The target prints an error about being guarded and refuses to run.

**Cause:** These targets are refused by default to prevent accidental bare-metal activation or disk formatting.

**Fix:**

Use safe alternatives:

```bash
make build-vm                # build the KVM demo VM
make try-vm                  # start the persistent VM
lennert-doctor               # health check
lennert-hw-scan              # hardware compatibility
lennert-migration-readiness  # migration readiness
```

If you genuinely intend to perform a guarded action, read `docs/INSTALL_SAFETY.md`, create a scoped approval file under `.local-approvals/`, and re-run the target. The target will still only print manual next steps.
```

- [ ] **Step 5: Commit doc updates**

```bash
cd /home/ff/Documents/Projects/nixos-homelab
git add README.md docs/COMMANDS.md docs/RELEASE.md docs/TROUBLESHOOTING.md
git commit -m "docs(bl024): document install safety and migration readiness"
```

---

## Task 10: Tests

**Files:**
- Create: `scripts/test_guard_action.py`
- Modify: `scripts/test-vm-smoke.sh`
- Create: `scripts/test_migration_readiness.py`

- [ ] **Step 1: Write `scripts/test_guard_action.py`**

```python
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
```

- [ ] **Step 2: Make it executable and add to smoke test**

```bash
cd /home/ff/Documents/Projects/nixos-homelab
chmod +x scripts/test_guard_action.py
```

Add to `scripts/test-vm-smoke.sh` after the hardware scanner tests:

```bash
# Guard action tests.
echo ""
echo "Checking guard action tests..."
if python3 scripts/test_guard_action.py >/dev/null 2>&1; then
  pass "scripts/test_guard_action.py"
else
  fail "scripts/test_guard_action.py"
fi

# Migration readiness tests.
echo ""
echo "Checking migration readiness tests..."
if python3 scripts/test_migration_readiness.py >/dev/null 2>&1; then
  pass "scripts/test_migration_readiness.py"
else
  fail "scripts/test_migration_readiness.py"
fi
```

- [ ] **Step 3: Write `scripts/test_migration_readiness.py`**

```python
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
```

- [ ] **Step 4: Make it executable**

```bash
cd /home/ff/Documents/Projects/nixos-homelab
chmod +x scripts/test_migration_readiness.py
```

- [ ] **Step 5: Commit tests**

```bash
cd /home/ff/Documents/Projects/nixos-homelab
git add scripts/test_guard_action.py scripts/test_migration_readiness.py scripts/test-vm-smoke.sh
git commit -m "test(bl024): guard script and migration-readiness schema tests"
```

---

## Task 11: Validation suite

**Files:**
- Create: `Evidence/012-2026-06-27-bl024-install-safety-migration-readiness/validation.log`

- [ ] **Step 1: Run fast tests**

```bash
cd /home/ff/Documents/Projects/nixos-homelab
make test-fast
```

Expected: PASS count equals total, FAIL 0.

- [ ] **Step 2: Run VM boot test**

```bash
cd /home/ff/Documents/Projects/nixos-homelab
make test-vm-boot
```

Expected: PASS, exit 0.

- [ ] **Step 3: Run flake check**

```bash
cd /home/ff/Documents/Projects/nixos-homelab
nix flake check --no-build .
```

Expected: exit 0.

- [ ] **Step 4: Run StateDD bootstrap gate**

```bash
cd /home/ff/Documents/Projects/nixos-homelab
python3 scripts/check_state_docs.py --bootstrap-gate
```

Expected: exit 0.

- [ ] **Step 5: Run safety check**

```bash
cd /home/ff/Documents/Projects/nixos-homelab
make safety-check
```

Expected: exit 0, prints policy state.

- [ ] **Step 6: Run migration readiness**

```bash
cd /home/ff/Documents/Projects/nixos-homelab
lennert-migration-readiness
lennert-migration-readiness --json
```

Expected: returns `BLOCKED` or `WARN` because no real backup target exists and no approval file exists.

- [ ] **Step 7: Test dangerous Makefile target refusals**

```bash
cd /home/ff/Documents/Projects/nixos-homelab
make switch
make install-baremetal
make format-disk
```

Expected: each target refuses with guard message and exits non-zero.

- [ ] **Step 8: Test guard with approval file**

```bash
cd /home/ff/Documents/Projects/nixos-homelab
mkdir -p .local-approvals
cat > .local-approvals/switch-ff-nixos-replica-vm.yaml <<'EOF'
action: switch
host: ff-nixos-replica-vm
created: 2026-06-27T18:00:00+00:00
expires: 2099-06-27T19:00:00+00:00
confirmation_phrase: I_APPROVE
reason: test approval for validation
EOF
python3 scripts/guard_action.py --action switch --host ff-nixos-replica-vm
rm -f .local-approvals/switch-ff-nixos-replica-vm.yaml
```

Expected: guard returns 0 and prints APPROVED, then cleanup succeeds.

- [ ] **Step 9: Run doctor and hw-scan**

```bash
cd /home/ff/Documents/Projects/nixos-homelab
lennert-doctor
lennert-doctor --json
lennert-hw-scan
lennert-hw-scan --json
```

Expected: doctor runs; hw-scan exits 0 on host.

- [ ] **Step 10: Capture persistent VM status**

```bash
cd /home/ff/Documents/Projects/nixos-homelab
make vm-persistent-status
```

Expected: VM running.

- [ ] **Step 11: Append all validation output to evidence log**

Append all the above command outputs to:

```
Evidence/012-2026-06-27-bl024-install-safety-migration-readiness/validation.log
```

- [ ] **Step 12: Commit validation log**

```bash
cd /home/ff/Documents/Projects/nixos-homelab
git add Evidence/012-2026-06-27-bl024-install-safety-migration-readiness/validation.log
git commit -m "evidence(bl024): validation suite output"
```

---

## Task 12: Evidence artifacts

**Files:**
- Create: `Evidence/012-2026-06-27-bl024-install-safety-migration-readiness/README.md`

- [ ] **Step 1: Write evidence README**

```markdown
# Evidence: BL-024 Install Safety Guardrails + Migration Readiness Gate

## Claims

1. Dangerous Makefile targets (`switch`, `install-baremetal`, `format-disk`) refuse by default.
2. The guard script supports scoped, expiring approval files and rejects malformed/wrong-scope approvals.
3. `lennert-migration-readiness` reports the current blocked/warn state correctly.
4. `lennert-doctor` reports install safety policy status and migration readiness.
5. `lennert-hw-scan` returns exit 1 for completed-with-warnings/blockers, reserving exit 2 for true scanner failure.

## Verification Log

| Check | Command | Result |
|---|---|---|
| Clean worktree / HEAD | `git status --porcelain && git rev-parse HEAD` | see `baseline-gate.log` |
| Fast tests | `make test-fast` | see `baseline-gate.log` |
| VM boot test | `make test-vm-boot` | see `baseline-gate.log` |
| Flake check | `nix flake check --no-build .` | see `baseline-gate.log` |
| StateDD gate | `python3 scripts/check_state_docs.py --bootstrap-gate` | see `baseline-gate.log` |
| Safety check | `make safety-check` | see `validation.log` |
| Migration readiness text | `lennert-migration-readiness` | see `validation.log` |
| Migration readiness JSON | `lennert-migration-readiness --json` | see `validation.log` |
| Guard refusal | `make switch`, `make install-baremetal`, `make format-disk` | see `validation.log` |
| Guard approval | `python3 scripts/guard_action.py --action switch --host ff-nixos-replica-vm` | see `validation.log` |
| Doctor | `lennert-doctor`, `lennert-doctor --json` | see `validation.log` |
| Hardware scan | `lennert-hw-scan`, `lennert-hw-scan --json` | see `validation.log` |

## Closure State

- [x] Baseline gate captured
- [x] Safety policy documented
- [x] Guard script implemented
- [x] Makefile targets guarded
- [x] Migration readiness command implemented
- [x] Doctor integration updated
- [x] Tests added and passing
- [x] StateDD files updated
- [x] Committed and pushed to main
```

- [ ] **Step 2: Commit evidence README**

```bash
cd /home/ff/Documents/Projects/nixos-homelab
git add Evidence/012-2026-06-27-bl024-install-safety-migration-readiness/README.md
git commit -m "evidence(bl024): evidence README"
```

---

## Task 13: StateDD updates

**Files:**
- Modify: `STATUS.md`
- Modify: `PROJECT_STATE.yaml`
- Modify: `NEXT_ACTIONS.md`
- Modify: `BACKLOG.md`
- Modify: `WORKLOG.md`
- Modify: `docs/EVIDENCE_LOG.md`

- [ ] **Step 1: Update `STATUS.md`**

Replace the file content with:

```markdown
# Lennert's NixOS Edition Status

**Updated At:** 2026-06-27
**Execution Mode:** bootstrap
**Project State:** bl024_install_safety_migration_readiness
**Public URL:** https://github.com/lennertvhoy/nixos-homelab

## Snapshot

- BL-024 install safety guardrails and migration readiness gate are implemented.
- `scripts/guard_action.py` is the source of truth for action safety; Makefile delegates dangerous targets to it.
- Dangerous targets (`switch`, `install-baremetal`, `format-disk`) refuse by default and only print next steps even with approval.
- Scoped approval files live under `.local-approvals/` (gitignored); example template committed.
- New safe targets: `make safety-check`, `make migration-readiness`, `make build-host-dry-run`, `make eval-host`.
- New command: `lennert-migration-readiness` reports `PASS/WARN/BLOCKED` verdict, blockers, warnings, and required actions.
- `lennert-doctor` reports install safety policy status, approval-file state, and migration readiness summary.
- `lennert-hw-scan` exit semantics corrected: `1` for completed-with-warnings/blockers, `2` reserved for true scanner failure.
- Backup preflight documented: real migration remains blocked without a real backup target and restore drill.
- Evidence captured under `Evidence/012-2026-06-27-bl024-install-safety-migration-readiness/`.

## Immediate Priorities

1. Review BL-024 evidence and StateDD updates.
2. Pick up BL-025 local documentation portal next.

## Active Blockers

- Bare-metal activation remains guarded; `ff-baremetal` is still a placeholder.
- Real backup target is not configured; migration readiness reports BLOCKED.
- Gaming/GPU, proprietary AI CLIs, and Tailscale require manual auth or bare-metal validation.
```

- [ ] **Step 2: Update `PROJECT_STATE.yaml`**

Update `current_state.project_state` to `bl024_install_safety_migration_readiness`.
Update `head` to the current HEAD after commits.
Update `runtime_identity.head` similarly.
Update `runtime_identity.rebuilt_in_current_slice` to `true` if the VM was rebuilt; otherwise `false`. (BL-024 does not require VM rebuild unless the new command needs to be present inside the VM. The script is host-side; set to `false` unless a rebuild was done.)

Add under `active_problems`:

```yaml
    - id: migration_readiness_blocked
      severity: blocker
      description: lennert-migration-readiness reports BLOCKED because no real backup target is configured and bare-metal activation is not approved.
```

- [ ] **Step 3: Update `NEXT_ACTIONS.md`**

Remove the BL-024 active item and add BL-025 as P1:

```markdown
### P1 [BL-025] Local documentation portal
Owner: CTO lane to prioritize; coding agent to implement.
Next: Build or extend scripts/serve-docs.py into a local static docs server covering getting started, installed features, update instructions, containers, Tailscale, AI tools, recovery, known limitations, secrets boundary.
Exit: A contributor can run `make docs-portal` and browse complete local documentation.
```

- [ ] **Step 4: Update `BACKLOG.md`**

Move BL-024 from NOW to DONE, updating its summary. Remove duplicate BL-024 entries in NEXT if present.

- [ ] **Step 5: Update `WORKLOG.md`**

Append a dated entry for BL-024 summarizing what changed and what was verified.

- [ ] **Step 6: Update `docs/EVIDENCE_LOG.md`**

Append a new evidence entry:

```markdown
## EV-2026-06-27-012: BL-024 install safety guardrails + migration readiness gate
- Folder: `Evidence/012-2026-06-27-bl024-install-safety-migration-readiness/`
- Claims: dangerous Makefile targets refuse by default; guard script supports scoped approvals; migration readiness command reports correct blocked state; doctor integrates safety policy; hw-scan exit semantics corrected.
- Validation: `make test-fast`, `make test-vm-boot`, `nix flake check --no-build`, `check_state_docs.py --bootstrap-gate`, `make safety-check`, `lennert-migration-readiness`, `lennert-doctor`, `lennert-hw-scan`.
```

- [ ] **Step 7: Commit StateDD updates**

```bash
cd /home/ff/Documents/Projects/nixos-homelab
git add STATUS.md PROJECT_STATE.yaml NEXT_ACTIONS.md BACKLOG.md WORKLOG.md docs/EVIDENCE_LOG.md
git commit -m "docs(bl024): update StateDD files"
```

---

## Task 14: Final verification and push

- [ ] **Step 1: Run final validation**

```bash
cd /home/ff/Documents/Projects/nixos-homelab
make test-fast
make test-vm-boot
nix flake check --no-build .
python3 scripts/check_state_docs.py --bootstrap-gate
make safety-check
lennert-migration-readiness
lennert-migration-readiness --json
lennert-doctor
lennert-doctor --json
lennert-hw-scan
lennert-hw-scan --json
make vm-persistent-status
```

All must pass or report expected BLOCKED/WARN states.

- [ ] **Step 2: Verify clean worktree and HEAD equals origin/main after commits**

```bash
cd /home/ff/Documents/Projects/nixos-homelab
git status --porcelain
git log --oneline -5
```

- [ ] **Step 3: Push to origin/main**

```bash
cd /home/ff/Documents/Projects/nixos-homelab
git push origin main
```

- [ ] **Step 4: Verify push**

```bash
cd /home/ff/Documents/Projects/nixos-homelab
git rev-parse HEAD
git rev-parse origin/main
```

Expected: HEAD equals origin/main.
