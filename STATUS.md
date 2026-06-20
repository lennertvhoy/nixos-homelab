# Lennert's NixOS Edition Status

**Updated At:** 2026-06-20
**Execution Mode:** bootstrap
**Project State:** shareable_nixos_edition_value_foundation
**Public URL:** https://github.com/lennertvhoy/nixos-homelab

## Snapshot

- Flake-first NixOS 26.05 configuration at `/home/ff/Documents/Projects/nixos-homelab`.
- BL-015 Value Foundation slice adds the full 17-item value backlog and implements command suite, guardrails, docs portal, profiles, and supporting docs.
- New commands: `lennert-system-about`, `lennert-doctor`, `lennert-hw-scan`, `lennert-first-run`.
- Makefile guardrails refuse `switch`, `install-baremetal`, and `format-disk` by default.
- KVM demo host `ff-nixos-replica-vm` was rebuilt and smoke-tested in this slice.
- Bare-metal activation remains guarded and blocked until Lennert explicitly approves it.

## Immediate Priorities

1. Verify BL-015 changes build, pass `nix flake check`, and boot the VM.
2. Capture evidence and update the evidence ledger.
3. Commit, push, and hand off.
4. Next slice: choose and proof a backup tool (BL-016) or wire automated VM boot tests (BL-018).

## Active Blockers

- Bare-metal activation is guarded, not a migration blocker: `ff-baremetal` remains a placeholder.
- Gaming/GPU, proprietary AI CLIs, and Tailscale require manual auth or bare-metal validation.
- Backup target and rollback procedure are documented but not yet implemented.

## Notes

- Keep `STATUS.md` short; detailed facts live in `PROJECT_STATE.yaml`, `docs/SHAREABILITY_MATRIX.md`, and `docs/PARITY_MATRIX.md`.
- Evidence artifacts live under `Evidence/<number>-<date>-<slug>/`.
