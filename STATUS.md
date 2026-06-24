# Lennert's NixOS Edition Status

**Updated At:** 2026-06-24
**Execution Mode:** bootstrap
**Project State:** bl019_role_profiles_implemented
**Public URL:** https://github.com/lennertvhoy/nixos-homelab

## Snapshot

- Flake-first NixOS 26.05 configuration at `/home/ff/Documents/Projects/nixos-homelab`.
- BL-019 role-based profiles implemented: composable `base`, `desktop`, `developer`, `ai-workstation`, `trainer`, `homelab-admin`, `gaming-media`, and `vm-kvm-parity` profiles.
- Capability modules (`desktop/gnome.nix`, `devtools/common.nix`, `devtools/agents.nix`, `gaming/default.nix`, `virtualization/kvm.nix`) are now gated by profile options.
- Fresh Fedora host discovery captured in `Evidence/007-2026-06-23-bl019-role-based-profiles/`; old package counts and GPU assumptions retired.
- Cross-platform contributor bootstrap script added at `scripts/bootstrap.sh` with `--dry-run` and explicit confirmation.
- Validation: `make test-fast` 21/21 passed, `make test-vm-boot` 9/9 passed, `nix flake check` passed.
- Bare-metal activation remains guarded and blocked until Lennert explicitly approves it.

## Immediate Priorities

1. Decide with the CTO lane whether to switch repo from `bootstrap` to `operating` mode.
2. Pick up BL-020 first-run setup wizard or BL-022 try-it/release path next.

## Active Blockers

- Bare-metal activation is guarded, not a migration blocker: `ff-baremetal` remains a placeholder.
- Gaming/GPU, proprietary AI CLIs, and Tailscale require manual auth or bare-metal validation.
- Real backup target is not configured; only the local restore drill is proven.

## Notes

- Keep `STATUS.md` short; detailed facts live in `PROJECT_STATE.yaml`, `docs/SHAREABILITY_MATRIX.md`, and `docs/PARITY_MATRIX.md`.
- Evidence artifacts live under `Evidence/<number>-<date>-<slug>/`.
