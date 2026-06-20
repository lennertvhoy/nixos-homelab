# Final Status: Shareable NixOS Edition Reframe

**Date:** 2026-06-20
**Branch:** `bl013-shareable-nixos-edition-reframe`
**Starting HEAD:** `c1228a9 BL-007 to BL-012: KVM functional parity sprint`

## What was accomplished

- Merged BL-007 to BL-012 sprint branch into `main` via fast-forward.
- Created `bl013-shareable-nixos-edition-reframe` from `main`.
- Rewrote `README.md` as a shareable NixOS Edition product README (12 required questions answered).
- Created `docs/PRODUCT_VISION.md`, `docs/SHAREABILITY_MATRIX.md`, `docs/SECRETS_AND_PERSONAL_STATE.md`, `docs/TRY_IT_IN_KVM.md`.
- Updated `docs/PARITY_MATRIX.md` from a migration dashboard to a functional feature dashboard.
- Updated StateDD files: `STATUS.md`, `PROJECT_STATE.yaml`, `PROJECT_DNA.yaml`, `PROJECT_ADAPTER.yaml`, `NEXT_ACTIONS.md`, `BACKLOG.md`, `docs/EVIDENCE_LOG.md`.
- Added `modules/README.md` documenting module categories and shareability boundary.
- Added `Makefile` with demo entrypoints: `check`, `build-vm`, `run-vm`, `run-vm-nested`, `run-vm-ssh`, `run-vm-headless`, `clean`.
- Preserved all BL-007 to BL-012 implementation files.

## Verification

| Check | Result |
| --- | --- |
| `python3 scripts/check_state_docs.py --bootstrap-gate` | PASSED |
| `nix flake check` | PASSED |
| `nixos-rebuild build-vm --flake .#ff-nixos-replica-vm` | PASSED |
| `./scripts/run-vm-nested.sh` | VM booted and reachable on SSH `localhost:2222` |
| Inside-VM smoke test (`nixos-version`, `podman --version`, `tailscale --version`) | PASSED |

## Runtime closure

- VM was started with `./scripts/run-vm-nested.sh`.
- SSH smoke test completed on `localhost:2222`.
- VM was shut down cleanly via the QEMU monitor socket.
- No stray QEMU, Podman, Docker, Tailscale, Steam, Flatpak, or test processes left running.

## Git state

- Branch: `bl013-shareable-nixos-edition-reframe`
- HEAD: `ce8a246 BL-013: reframe project as shareable NixOS Edition foundation`
- Remote: `origin https://github.com/lennertvhoy/nixos-homelab.git`
- `main` contains both the sprint work and the reframe work after fast-forward merges.
- Push status: both `main` and `bl013-shareable-nixos-edition-reframe` pushed to origin.
- Worktree status: clean.

## Evidence budget

Files in `Evidence/004-2026-06-20-shareable-nixos-edition-reframe/`:

1. `preflight.md`
2. `branch-integration.md`
3. `product-reframe.md`
4. `docs-summary.md`
5. `build-summary.md`
6. `build-log.txt`
7. `flake-check-log.txt`
8. `vm-smoke-proof.md`
9. `vm-console.log`
10. `shareability-matrix-summary.md`
11. `final-status.md`

Total: 11 files (within the 12-file budget).

## Remaining risks / gaps

- Gaming/GPU validation is still partial.
- Flathub remote is not pre-configured.
- Proprietary AI CLIs require manual install/auth.
- Backup target, rollback procedure, and NixOS installation media are undefined.
- Bare-metal activation remains guarded.

## Next recommended action

- Pick up [BL-009] gaming/media shareability cleanup or [BL-014] backup/rollback planning.
- Consider switching the repo from `bootstrap` to `operating` mode once the CTO lane agrees the foundation is stable.
