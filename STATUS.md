# Lennert's NixOS Edition Status

**Updated At:** 2026-06-20
**Execution Mode:** bootstrap
**Project State:** shareable_nixos_edition_foundation
**Public URL:** https://github.com/lennertvhoy/nixos-homelab

## Snapshot

- Flake-first NixOS 26.05 configuration at `/home/ff/Documents/Projects/nixos-homelab`.
- Product framing corrected: this is a shareable NixOS Edition foundation, not primarily a migration parity project.
- BL-007 to BL-012 sprint work preserved in `main` and on branch `bl013-shareable-nixos-edition-reframe`.
- KVM demo host `ff-nixos-replica-vm` is the primary public entrypoint.
- Shareability boundary documented in `docs/SHAREABILITY_MATRIX.md` and `docs/SECRETS_AND_PERSONAL_STATE.md`.
- Bare-metal activation remains guarded and blocked until Lennert explicitly approves it.

## Immediate Priorities

1. Verify the reframe builds and the VM still boots (this session).
2. Complete `Makefile` demo entrypoints (`make build-vm`, `make run-vm`, etc.).
3. Update `PROJECT_STATE.yaml` and evidence ledger for the new framing.
4. Close the reframe branch and push to GitHub.

## Active Blockers

- Bare-metal activation is guarded, not a migration blocker: `ff-baremetal` remains a placeholder.
- Gaming/GPU, proprietary AI CLIs, and Tailscale require manual auth or bare-metal validation.
- Backup target and rollback procedure are still undefined.

## Notes

- Keep `STATUS.md` short; detailed facts live in `PROJECT_STATE.yaml`, `docs/SHAREABILITY_MATRIX.md`, and `docs/PARITY_MATRIX.md`.
- Evidence artifacts live under `Evidence/<number>-<date>-<slug>/`.
