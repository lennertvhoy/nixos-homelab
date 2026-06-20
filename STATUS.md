# NixOS Homelab Status

**Updated At:** 2026-06-20 15:05 CEST
**Execution Mode:** bootstrap
**Project State:** nested_virt_parity_proven
**Public URL:** not configured

## Snapshot

- Flake-first NixOS 26.05 KVM replica at `/home/ff/Documents/Projects/nixos-homelab`.
- BL-006 virtualization/nested virt parity proven inside the rebuilt VM.
- Replica VM boots to GDM as `ff`; `/dev/kvm`, libvirtd, QEMU tools work inside.
- A real nested Alpine Linux VM boots under `-enable-kvm` inside the replica.
- Evidence captured in `Evidence/002-2026-06-20-bl006-nested-virtualization-parity/`.
- BL-007 container parity is the next active item.
- Bare-metal migration remains blocked until user-approved VM parity.

## Immediate Priorities

1. Commit BL-006 changes and evidence.
2. Begin BL-007 container parity.
3. Keep the flake evaluable after each change.

## Active Blockers

- None.

## Notes

- Keep `STATUS.md` short; detailed facts live in `PROJECT_STATE.yaml`.
- Evidence artifacts live under `Evidence/<number>-<date>-<slug>/`.
- Nested acceleration requires launching the replica VM with `-cpu host`;
  the default `build-vm` runner uses `-cpu max`, which hides nested virt extensions.
