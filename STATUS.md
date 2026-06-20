# NixOS Homelab Status

**Updated At:** 2026-06-20 14:10 CEST
**Execution Mode:** bootstrap
**Project State:** desktop_dev_parity_vm_built
**Public URL:** not configured

## Snapshot

- Flake-first NixOS 26.05 KVM replica project at `/home/ff/Documents/Projects/nixos-homelab`.
- BL-005 desktop/dev parity encoded in the flake and verified in the rebuilt VM.
- VM boots, logs in as `ff`, shows dark GNOME desktop, and runs Ghostty with `nixos-version` 26.05 Yarara.
- Evidence captured in `Evidence/001-2026-06-20-bl005-desktop-dev-parity/`.
- BL-006 virtualization/nested virt parity is the next active item.
- Bare-metal migration remains blocked until user-approved VM functional parity.

## Immediate Priorities

1. Commit BL-005 changes and evidence.
2. Begin BL-006 virtualization/nested virtualization parity.
3. Keep the flake evaluable after each change.

## Active Blockers

- None.

## Notes

- Keep `STATUS.md` short; detailed facts live in `PROJECT_STATE.yaml`.
- Evidence artifacts live under `Evidence/<number>-<date>-<slug>/`.
