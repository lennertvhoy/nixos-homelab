# BL-023 Baseline Validation Summary

**Slice:** Hardware compatibility scanner hardening  
**Date:** 2026-06-27  
**Host:** ff-fedora (Fedora Linux 44 Workstation Edition)  
**Repo:** /home/ff/Documents/Projects/nixos-homelab  
**Branch:** main  
**Baseline HEAD:** 88e2adef3ffba82b159c55562221aa161d8f7864

## What changed

- Rewrote `scripts/bin/lennert-hw-scan` as a self-contained Python 3 script using only the stdlib.
- Added `--json`, `--no-redact`, and `--help` modes.
- Added stable JSON schema with `schema_version` field.
- Added privacy-safe redaction for MACs, serials, UUIDs, disk IDs, WWNs, by-id paths, and hostname.
- Added migration risk classification: `scan_verdict` (`PASS`/`WARN`/`BLOCKED`) plus `blockers`, `warnings`, `risk_notes`.
- Added `scripts/test_hw_scan.py` with parser and redaction tests using `fixtures/hw_scan_fake/`.
- Updated `scripts/test-vm-smoke.sh` to validate the scanner and accept exit code `1` as a warning.
- Integrated best-effort hardware scan into `lennert-doctor` with a 15-second timeout.
- Added `python3` to `modules/lennert-cli/default.nix` system packages.
- Added `docs/HARDWARE_COMPATIBILITY.md`; updated `docs/COMMANDS.md`, `docs/RELEASE.md`, `docs/TROUBLESHOOTING.md`.

## Validation results

| Command | Result |
|---|---|
| `make test-fast` | PASS (38/38) |
| `make test-vm-boot` | PASS (9/9) |
| `nix flake check --no-build` | PASS |
| `python3 scripts/check_state_docs.py --bootstrap-gate` | PASS |
| `python3 scripts/test_hw_scan.py` | PASS (14/14) |
| `lennert-hw-scan` (host) | PASS, exit 0 |
| `lennert-hw-scan --json` (host) | PASS, exit 0 |
| `lennert-hw-scan` (persistent VM) | BLOCKED, exit 2 (expected VM-limited output) |
| `lennert-hw-scan --json` (persistent VM) | BLOCKED, exit 2 (expected VM-limited output) |
| `lennert-doctor` (host) | release_readiness PASS, hardware compatibility OK |

## Host scan verdict

- `scan_verdict`: PASS
- Blockers: none
- Warnings: none
- Risk notes: AMD GPU detected; mesa drivers usually work out of the box

## Persistent VM scan verdict

- `scan_verdict`: BLOCKED
- Blockers:
  - CPU lacks hardware virtualization (vmx/svm); KVM demo cannot run
  - Boot mode is BIOS; this NixOS profile expects UEFI for systemd-boot
- Warnings:
  - Less than 8 GiB RAM; desktop experience may be constrained
  - /dev/kvm missing; the KVM demo will be slow or unavailable

The VM-limited BLOCKED verdict is expected and correct. It reflects the emulated CPU, BIOS boot mode, and absence of nested KVM inside the demo VM, not a real bare-metal problem.

## Remaining risks

- Redaction patterns are heuristic; unusual identifier formats may need future hardening.
- Display/session detection is limited inside VMs and some Wayland sessions.
- Secure Boot and TPM detection depend on optional tools (`mokutil`) and kernel config.
- Scanner does not yet evaluate specific Wi-Fi/Bluetooth firmware availability in NixOS; it only flags presence.
- Bare-metal activation remains guarded and blocked until Lennert explicitly approves it.

## Evidence artifacts

- `host-scan-redacted.txt`
- `host-scan-redacted.json`
- `vm-scan-redacted.txt`
- `vm-scan-redacted.json`
- `redaction-proof.txt`
- `doctor-integration-proof.txt`
- `validation-logs.txt`
