# NEXT_ACTIONS - Active Execution Queue

**Updated At:** 2026-06-27
**Execution Mode:** bootstrap
**Max Items:** 10

## Active Work

### P1 [BL-022] Try-it / release path
Owner: CTO lane to prioritize; coding agent to implement the agreed slice.
Next: Create a complete clone/build/run guide, outline a GitHub release plan, and add screenshots/demo assets for the shareable NixOS Edition. Document troubleshooting for common VM boot and SSH issues.
Exit: A new contributor can clone the repo, run `make build-vm && make run-vm`, and reach the GNOME login screen by following only the README and `docs/TRY_IT_IN_KVM.md`.

## Completed This Session

- BL-021B doctor follow-up:
  - Added `clock/time sync` health check to `scripts/bin/lennert-doctor` (timezone, current time, NTP daemon status).
  - Updated `docs/COMMANDS.md` to document the new check.
- BL-020.6 persistent VM manual UX smoke test:
  - Verified GDM login, GNOME desktop load, Ghostty terminal (Super+Return), command suite (`lennert-doctor`, `lennert-doctor --json`, `lennert-first-run --dry-run`), reboot persistence, and correct time inside `ff-nixos-replica-vm-persistent`.
  - Captured screenshots and command output in `Evidence/009-2026-06-27-persistent-virt-manager-vm/`.
  - Confirmed the earlier stale-time observation was not reproduced; guest time is set from host RTC.
- Updated `docs/PERSISTENT_VM.md` with the exact manual test checklist and time-sync note.
- Updated evidence summaries and StateDD files.
- Verified (fresh): `make test-fast` 34/34 passed, `make test-vm-boot` 9/9 passed, `nix flake check --no-build` passed, `check_state_docs.py --bootstrap-gate` passed.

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
