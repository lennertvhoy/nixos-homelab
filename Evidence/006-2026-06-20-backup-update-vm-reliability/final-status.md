# Final Status: BL-016/017/018 Reliability Sprint

**Date:** 2026-06-20
**Slice:** BL-016 Backup / rollback / restore drill + BL-017 Update/maintenance workflow + BL-018 Automated VM test suite
**Implementation HEAD:** `ad532f51d72d3df3e12c6a4f96cda29ccfbdba11`
**Evidence/StateDD HEAD:** current `main` (final-status.md and StateDD updates committed after the implementation commit)
**Branch:** `main`
**Repo:** `/home/ff/Documents/Projects/nixos-homelab`
**Remote:** `origin https://github.com/lennertvhoy/nixos-homelab.git`

## Outcome

All three backlog items are moved to DONE in `BACKLOG.md` as foundation milestones.
The shareable NixOS Edition now has:

- A backup/restore drill foundation using restic.
- A documented, Makefile-driven safe update and maintenance workflow.
- An automated VM boot regression test that boots the replica, runs SSH checks, and shuts down cleanly.

## Verification summary

| Check | Result |
|---|---|
| `python3 scripts/check_state_docs.py --bootstrap-gate` | PASSED |
| `nix flake check` | PASSED |
| `make update-build-vm` | PASSED |
| `make test-vm-smoke` (21 checks) | PASSED |
| `make test-vm-boot` (9 checks) | PASSED |
| `make test-all` (30 checks) | PASSED |
| `make update-check` | PASSED |
| Host `lennert-backup-demo` (via `nix-shell -p restic`) | matched |
| Inside-VM `lennert-backup-demo` | matched |
| Host command suite (`system-about`, `doctor`, `hw-scan`, `first-run`) | PASSED |
| Inside-VM command suite proof | PASSED |

## What changed

- Added `modules/backup/default.nix`.
- Added `scripts/bin/lennert-backup-status` and `scripts/bin/lennert-backup-demo`.
- Added `scripts/test-vm-boot.sh`.
- Added Makefile targets: `update-lock`, `update-check`, `update-build-vm`, `update-test-vm`, `update-promote`, `test-fast`, `test-vm-boot`, `test-all`.
- Updated `lennert-doctor`, `lennert-system-about`, and `lennert-first-run`.
- Created `docs/UPDATE_AND_MAINTENANCE.md`.
- Rewrote/updated `docs/BACKUP_AND_ROLLBACK.md`, `docs/TESTING.md`, `docs/COMMANDS.md`, `README.md`.
- Updated StateDD: `STATUS.md`, `PROJECT_STATE.yaml`, `PROJECT_DNA.yaml`, `PROJECT_ADAPTER.yaml`, `NEXT_ACTIONS.md`, `BACKLOG.md`, `WORKLOG.md`.
- Added evidence entry `EV-2026-06-20-006` to `docs/EVIDENCE_LOG.md`.

## Honest limitations

- Real external backup target and schedule are **not** configured; only the local restore drill is proven.
- `lennert-backup-status` inside the VM reports `WARN` because no real target exists.
- `lennert-backup-status` on the host reports `SKIP` because restic is not on the host PATH outside `nix-shell`.
- Gaming/GPU, proprietary AI CLIs, and Tailscale still require manual auth or bare-metal validation.
- Bare-metal activation remains guarded.

## Next recommended action

- Push this commit to `origin/main`.
- Decide with the CTO lane whether to switch repo mode from `bootstrap` to `operating`.
- Pick up BL-019 role-based profiles or BL-022 try-it/release path.
