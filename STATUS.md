# Lennert's NixOS Edition Status

**Updated At:** 2026-06-27
**Execution Mode:** bootstrap
**Project State:** bl021_doctor_verified
**Public URL:** https://github.com/lennertvhoy/nixos-homelab

## Snapshot

- Flake-first NixOS 26.05 configuration at `/home/ff/Documents/Projects/nixos-homelab`.
- BL-021 doctor verified and BL-020.5 persistent libvirt VM operational: `lennert-doctor --json` runs inside `ff-nixos-replica-vm-persistent` (SSH localhost:2223, SPICE, virt-manager) and reports OK/WARN/MANUAL/BLOCKED/SKIP for every documented area.
- BL-020 first-run wizard verified and BL-019 role-based profiles implemented; capability modules are gated by profile options.
- Cross-platform contributor bootstrap script added at `scripts/bootstrap.sh` with `--dry-run` and explicit confirmation.
- Validation: `make test-fast` 34/34 passed, `make test-vm-boot` 9/9 passed, `nix flake check --no-build` passed.
- Bare-metal activation remains guarded and blocked until Lennert explicitly approves it.

## Immediate Priorities

1. Decide with the CTO lane whether to switch repo from `bootstrap` to `operating` mode.
2. Pick up BL-022 try-it / release path next.

## Active Blockers

- Bare-metal activation is guarded, not a migration blocker: `ff-baremetal` remains a placeholder.
- Gaming/GPU, proprietary AI CLIs, and Tailscale require manual auth or bare-metal validation.
- Real backup target is not configured; only the local restore drill is proven.

## Notes

- Keep `STATUS.md` short; detailed facts live in `PROJECT_STATE.yaml`, `docs/SHAREABILITY_MATRIX.md`, and `docs/PARITY_MATRIX.md`.
- Evidence artifacts live under `Evidence/<number>-<date>-<slug>/`.
