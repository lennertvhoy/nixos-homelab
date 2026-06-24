# Lennert's NixOS Edition Status

**Updated At:** 2026-06-23
**Execution Mode:** bootstrap
**Project State:** bl016_017_018_pushed
**Public URL:** https://github.com/lennertvhoy/nixos-homelab

## Snapshot

- Flake-first NixOS 26.05 configuration at `/home/ff/Documents/Projects/nixos-homelab`.
- BL-016 backup/restore drill foundation, BL-017 update/maintenance workflow, and BL-018 automated VM boot test are committed and pushed to origin/main at `103defc`.
- Command suite integration updated: system-about, doctor, first-run reference backup/update/test commands.
- Bare-metal activation remains guarded and blocked until Lennert explicitly approves it.

## Immediate Priorities

1. Decide with the CTO lane whether to switch repo from `bootstrap` to `operating` mode.
2. Pick up BL-019 role-based profiles next.

## Active Blockers

- Bare-metal activation is guarded, not a migration blocker: `ff-baremetal` remains a placeholder.
- Gaming/GPU, proprietary AI CLIs, and Tailscale require manual auth or bare-metal validation.
- Real backup target is not configured; only the local restore drill is proven.

## Notes

- Keep `STATUS.md` short; detailed facts live in `PROJECT_STATE.yaml`, `docs/SHAREABILITY_MATRIX.md`, and `docs/PARITY_MATRIX.md`.
- Evidence artifacts live under `Evidence/<number>-<date>-<slug>/`.
