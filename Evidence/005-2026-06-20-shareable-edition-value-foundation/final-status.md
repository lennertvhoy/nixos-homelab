# Final Status: BL-015 Shareable NixOS Edition Value Foundation

**Date:** 2026-06-20
**Branch:** main
**Starting HEAD:** 7ffcf73eb29e021befcf164f5869e267d32c8063

## What was accomplished

- Expanded `BACKLOG.md` with all 17 identified value features as BL-016 through BL-032.
- Updated `NEXT_ACTIONS.md` to make BL-015 the active P0 slice and queued follow-ups.
- Implemented the `scripts/bin/` command suite:
  - `lennert-system-about`
  - `lennert-doctor`
  - `lennert-hw-scan`
  - `lennert-first-run`
- Added `modules/lennert-cli/default.nix` to install the command suite into the VM.
- Added `modules/profiles/default.nix` role profile foundation with `developer` and `homelab-admin` groupings.
- Wired both modules into `hosts/ff-nixos-replica-vm/default.nix` with `lennertnixos.profile = "daily-desktop"`.
- Added Makefile guardrails that refuse `switch`, `install-baremetal`, and `format-disk` by default.
- Added local docs portal (`scripts/serve-docs.py`, `make docs-portal`).
- Added VM smoke test foundation (`scripts/test-vm-smoke.sh`, `make test-vm-smoke`).
- Added supporting docs:
  - `docs/PROFILES.md`
  - `docs/BACKUP_AND_ROLLBACK.md`
  - `docs/SECRET_ONBOARDING.md`
  - `docs/DATA_SYNC_AND_FILES.md`
  - `docs/TRAINER_MODE.md`
  - `docs/HOMELAB_ADMIN_MODE.md`
  - `docs/AI_WORKSTATION_MODE.md`
  - `docs/ACCESSIBILITY.md`
  - `docs/COMMANDS.md`
  - `docs/TESTING.md`
  - `docs/LOCAL_DOCS_PORTAL.md`
- Updated `README.md` with command suite and docs portal sections.
- Updated StateDD files: `STATUS.md`, `PROJECT_STATE.yaml`, `PROJECT_DNA.yaml`, `PROJECT_ADAPTER.yaml`, `WORKLOG.md`, `docs/EVIDENCE_LOG.md`.
- Added `docs/superpowers/plans/2026-06-20-shareable-edition-value-foundation.md`.

## Verification

| Check | Result |
|---|---|
| `python3 scripts/check_state_docs.py --bootstrap-gate` | PASSED |
| `nix flake check` | PASSED |
| `nix run nixpkgs#nixos-rebuild -- build-vm --flake .#ff-nixos-replica-vm` | PASSED |
| `make test-vm-smoke` | PASSED (21/21) |
| `make switch` / `install-baremetal` / `format-disk` without approval | REFUSED |
| `make switch` with `.human-approved-baremetal` | Only prints next steps |
| VM boot via `./scripts/run-vm-ssh.sh` | PASSED |
| Inside-VM `lennert-system-about` | PASSED |
| Inside-VM `lennert-doctor --json` | PASSED |
| Inside-VM `lennert-hw-scan --json` | PASSED |
| Inside-VM `lennert-first-run --dry-run` | PASSED |

## Runtime closure

- VM was launched with `./scripts/run-vm-ssh.sh`.
- SSH smoke test completed on `localhost:2222`.
- VM was powered off cleanly.
- No stray QEMU, Podman, Docker, Tailscale, Steam, Flatpak, docs server, or test processes remain.

## Git state

- Branch: main
- Starting HEAD: 7ffcf73eb29e021befcf164f5869e267d32c8063
- Final HEAD: c09dfb2e6bed6df98b3e6219a3b8cb2cff1e76da
- Remote: origin https://github.com/lennertvhoy/nixos-homelab.git
- Push status: pushed to origin/main (7ffcf73..c09dfb2)
- HEAD reconciliation: corrected during BL-016 preflight; the true final HEAD is c09dfb2 because c09dfb2 is the follow-up chore commit that updated this evidence file.
- Worktree status: clean

## Evidence budget

Files in `Evidence/005-2026-06-20-shareable-edition-value-foundation/`:

1. `preflight.md`
2. `backlog-expansion.md`
3. `command-suite-proof.md`
4. `safety-guardrails-proof.md`
5. `first-run-proof.md`
6. `doctor-hwscan-proof.md`
7. `docs-portal-proof.md`
8. `profiles-proof.md`
9. `vm-smoke-proof.md`
10. `build-summary.md`
11. `test-summary.md`
12. `final-status.md`

Total: 12 files (within budget).

## Remaining risks / gaps

- `lennert-doctor` reports SKIP for flake health inside the VM because the flake is not copied to `/etc/nixos`.
- Gaming/GPU validation remains partial.
- Flathub remote is not pre-configured.
- Backup target and restore procedure are documented but not implemented.
- Several role profiles are stubs.
- Full accessibility options are documented but not configured.

## Next recommended action

- Pick up [BL-016] backup/restore drill, [BL-017] update/maintenance workflow, or [BL-018] automated VM test suite.
