# Lennert's NixOS Edition Status

**Updated At:** 2026-06-20
**Execution Mode:** bootstrap
**Project State:** backup_update_vm_reliability_foundation
**Public URL:** https://github.com/lennertvhoy/nixos-homelab

## Snapshot

- Flake-first NixOS 26.05 configuration at `/home/ff/Documents/Projects/nixos-homelab`.
- BL-016 backup/restore drill foundation added: restic module, `lennert-backup-status`, `lennert-backup-demo`, updated `docs/BACKUP_AND_ROLLBACK.md`.
- BL-017 safe update/maintenance workflow added: `make update-lock/check/build-vm/test-vm/promote`, `docs/UPDATE_AND_MAINTENANCE.md`.
- BL-018 automated VM boot test added: `scripts/test-vm-boot.sh`, `make test-vm-boot`, `make test-all`.
- Command suite integration updated: system-about, doctor, first-run reference backup/update/test commands.
- BL-015 HEAD contradiction reconciled: local and origin `main` are both at `c09dfb2...`.
- Bare-metal activation remains guarded and blocked until Lennert explicitly approves it.

## Immediate Priorities

1. Commit the BL-016/017/018 slice and push to origin/main.
2. Decide with the CTO lane whether to switch repo from `bootstrap` to `operating` mode.
3. Pick up BL-019 role-based profiles or BL-022 try-it/release path next.

## Active Blockers

- Bare-metal activation is guarded, not a migration blocker: `ff-baremetal` remains a placeholder.
- Gaming/GPU, proprietary AI CLIs, and Tailscale require manual auth or bare-metal validation.
- Real backup target is not configured; only the local restore drill is proven.

## Notes

- Keep `STATUS.md` short; detailed facts live in `PROJECT_STATE.yaml`, `docs/SHAREABILITY_MATRIX.md`, and `docs/PARITY_MATRIX.md`.
- Evidence artifacts live under `Evidence/<number>-<date>-<slug>/`.
