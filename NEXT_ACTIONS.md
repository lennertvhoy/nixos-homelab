# NEXT_ACTIONS - Active Execution Queue

**Updated At:** 2026-06-24
**Execution Mode:** bootstrap
**Max Items:** 10

## Active Work

### P1 [BL-021] Doctor / health-check command
Owner: CTO lane to prioritize; coding agent to implement the agreed slice.
Next: Verify `lennert-doctor` covers flake health, NixOS generation, internet, disk space, Podman, Tailscale, GitHub auth, Flatpak/Flathub, Steam/GPU/Vulkan, SSH, backup status, and bare-metal guard status. Add any missing checks and ensure `--json` output is complete.
Exit: `lennert-doctor` and `lennert-doctor --json` run without errors in the VM and report OK/WARN/MANUAL/BLOCKED/SKIP for every documented area.

## Completed This Session

- Verified BL-020 first-run setup wizard inside `ff-nixos-replica-vm`.
- Captured evidence in `Evidence/008-2026-06-27-bl020-first-run-wizard/`.
- Verified: `make test-fast` 21/21 passed, `make test-vm-boot` 9/9 passed, `nix flake check` passed.
- Moved BL-020 to DONE; promoted BL-021 to active work.

## Previously Completed

- Refreshed the Fedora host inventory with read-only discovery and captured evidence.
- Implemented composable role-based profiles: `base`, `desktop`, `developer`, `ai-workstation`, `trainer`, `homelab-admin`, `gaming-media`, `vm-kvm-parity`.
- Gated capability modules by profile options in `modules/{desktop,devtools,gaming,virtualization}`.
- Updated `hosts/ff-nixos-replica-vm/default.nix` to enable the new profile options.
- Added cross-platform contributor bootstrap script `scripts/bootstrap.sh`.
- Updated `docs/PROFILES.md` with profile matrix, usage, consent notes, and KVM testing instructions.
- Verified: `make test-fast` 21/21 passed, `make test-vm-boot` 9/9 passed, `nix flake check` passed.

## Queue Rules

- Keep this file short.
- List only active, open work.
- Remove completed items immediately.
- Every active item must reference a backlog ID like `[BL-XXX]`.
- Include owner, next action, and exit criteria when items exist.
