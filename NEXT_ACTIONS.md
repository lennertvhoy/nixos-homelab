# NEXT_ACTIONS - Active Execution Queue

**Updated At:** 2026-06-24
**Execution Mode:** bootstrap
**Max Items:** 10

## Active Work

### P1 [BL-022] Try-it / release path
Owner: CTO lane to prioritize; coding agent to implement the agreed slice.
Next: Create a complete clone/build/run guide, outline a GitHub release plan, and add screenshots/demo assets for the shareable NixOS Edition. Document troubleshooting for common VM boot and SSH issues.
Exit: A new contributor can clone the repo, run `make build-vm && make run-vm`, and reach the GNOME login screen by following only the README and `docs/TRY_IT_IN_KVM.md`.

## Completed This Session

- Added persistent libvirt/virt-manager test VM as BL-020.5:
  - Created `scripts/vm-persistent-{create,start,stop,rebuild,delete,status}.sh` + common helper.
  - Added `make vm-persistent-*` targets.
  - Verified `ff-nixos-replica-vm-persistent` boots, appears in `virsh list --all`, and exposes SSH on localhost:2223.
  - Added `docs/PERSISTENT_VM.md`.
- Implemented/verified BL-021 doctor / health-check command:
  - Enhanced `lennert-doctor` with VM mode detection, host identity, required commands, container stack, VM/KVM readiness, first-run onboarding, persistent VM availability, StateDD consistency.
  - Verified `lennert-doctor --json` inside the persistent VM and on the host.
  - Updated `docs/COMMANDS.md` with the new checks.
- Captured evidence in `Evidence/009-2026-06-27-persistent-virt-manager-vm/` and `Evidence/009-2026-06-27-bl021-doctor-health-check/`.
- Verified: `make test-fast` 34/34 passed, `make test-vm-boot` 9/9 passed, `nix flake check --no-build` passed.
- Moved BL-020.5 and BL-021 to DONE; promoted BL-022 to active work.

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
