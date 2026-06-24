# NEXT_ACTIONS - Active Execution Queue

**Updated At:** 2026-06-24
**Execution Mode:** bootstrap
**Max Items:** 10

## Active Work

### P1 [BL-020] First-run setup wizard
Owner: CTO lane to prioritize; coding agent to implement the agreed slice.
Next: Expand `lennert-first-run` to guide users through Git name/email, GitHub CLI auth, Tailscale auth, Flathub setup, SSH key generation, browser profile notes, AI CLI auth notes, timezone/keyboard/language checks.
Exit: `lennert-first-run` runs without errors in the VM and covers the documented consent-based onboarding steps.

## Completed This Session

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
