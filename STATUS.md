# Lennert's NixOS Edition Status

**Updated At:** 2026-06-27
**Execution Mode:** bootstrap
**Project State:** bl023_hardware_scanner_hardened
**Public URL:** https://github.com/lennertvhoy/nixos-homelab

## Snapshot

- BL-023 hardware compatibility scanner is hardened: `lennert-hw-scan` is now a Python 3 script with stable JSON schema, redaction, and migration risk classification.
- Scanner covers CPU/virt, RAM, GPU, storage, boot/Secure Boot/TPM, network, audio, display, battery, kernel/OS, KVM/libvirt, Nix, and missing tools.
- Modes: default text, `--json`, `--no-redact` (with warning). Exit codes 0/1/2 mean OK/warnings/true failure.
- `lennert-doctor` calls the scanner best-effort with a 15-second timeout; added `scripts/test_hw_scan.py`, fixtures, and smoke-test updates.
- Added `docs/HARDWARE_COMPATIBILITY.md`; updated `docs/COMMANDS.md`, `docs/RELEASE.md`, `docs/TROUBLESHOOTING.md`.
- Persistent VM was rebuilt with the new scanner; host scan verdict PASS, VM scan verdict BLOCKED (expected VM limits).
- Validation (fresh): `make test-fast` 38/38, `make test-vm-boot` 9/9, `nix flake check --no-build`, `check_state_docs.py --bootstrap-gate`, `test_hw_scan.py` 14/14 all passed.

## Immediate Priorities

1. Review BL-023 evidence and StateDD updates.
2. Pick up BL-024 install safety guardrails next.

## Active Blockers

- Bare-metal activation is guarded, not a migration blocker: `ff-baremetal` remains a placeholder.
- Gaming/GPU, proprietary AI CLIs, and Tailscale require manual auth or bare-metal validation.
- Real backup target is not configured; only the local restore drill is proven.
- The NixOS test VM has no NTP daemon; time is set from the host RTC at boot (documented and reported by `lennert-doctor`).

## Notes

- Keep `STATUS.md` short; detailed facts live in `PROJECT_STATE.yaml`, `docs/SHAREABILITY_MATRIX.md`, and `docs/PARITY_MATRIX.md`.
- Evidence artifacts live under `Evidence/<number>-<date>-<slug>/`.
