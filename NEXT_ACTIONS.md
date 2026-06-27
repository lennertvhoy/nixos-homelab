# NEXT_ACTIONS - Active Execution Queue

**Updated At:** 2026-06-27
**Execution Mode:** bootstrap
**Max Items:** 10

## Active Work

### P1 [BL-024] Install safety guardrails
Owner: CTO lane to prioritize; coding agent to implement.
Next: Add Makefile guardrails and approval-file policy so `make switch`/`install-baremetal`/`format-disk` remain blocked by default, disk formatting is forbidden unless explicitly approved, and dangerous commands are documented and guarded.
Exit: A contributor cannot accidentally activate bare metal or format a disk; explicit human approval is required and audited in StateDD.

## Completed This Session

- [BL-023] **Hardware compatibility scanner hardening**:
  - Rewrote `scripts/bin/lennert-hw-scan` as a self-contained Python 3 script using only the stdlib.
  - Added stable JSON schema with `schema_version`, `scan_verdict` (`PASS`/`WARN`/`BLOCKED`), `blockers`, `warnings`, `risk_notes`.
  - Added default redaction of MACs, serials, UUIDs, disk IDs, WWNs, by-id paths, and hostname; added `--no-redact` with warning.
  - Added exit codes 0 (OK), 1 (warnings), 2 (true failure / unsupported environment).
  - Added coverage for CPU/virtualization, RAM, GPU/driver notes, storage risk signals, boot mode, Secure Boot, TPM, network, audio, display/session, battery, kernel/OS, KVM/libvirt readiness, Nix availability, missing tools.
  - Added `scripts/test_hw_scan.py` with parser and redaction tests using `fixtures/hw_scan_fake/`.
  - Updated `scripts/test-vm-smoke.sh` to validate the scanner and accept exit code 1 as a warning.
  - Integrated best-effort hardware scan into `lennert-doctor` with a 15-second timeout; keeps doctor fast and non-fragile.
  - Added `python3` to `modules/lennert-cli/default.nix` system packages.
  - Created `docs/HARDWARE_COMPATIBILITY.md`; updated `docs/COMMANDS.md`, `docs/RELEASE.md`, `docs/TROUBLESHOOTING.md`.
  - Rebuilt persistent VM `ff-nixos-replica-vm-persistent` to pick up the new scanner.
  - Captured evidence under `Evidence/011-2026-06-27-bl023-hardware-compatibility-scanner/`.
  - Updated StateDD files.
  - Verified (fresh): `make test-fast` 38/38 passed, `make test-vm-boot` 9/9 passed, `nix flake check --no-build` passed, `check_state_docs.py --bootstrap-gate` passed, `scripts/test_hw_scan.py` 14/14 passed.

## Queue Rules

- Keep this file short.
- List only active, open work.
- Remove completed items immediately.
- Every active item must reference a backlog ID like `[BL-XXX]`.
- Include owner, next action, and exit criteria when items exist.
