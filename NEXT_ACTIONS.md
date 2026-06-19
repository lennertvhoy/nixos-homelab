# NEXT_ACTIONS - Active Execution Queue

**Updated At:** 2026-06-20 00:15 CEST
**Execution Mode:** bootstrap
**Max Items:** 10

## Active Work

### P0 [BL-005] Desktop/dev parity
Owner: coding agent
Next: port GNOME settings, browser defaults, shell config, and essential dotfiles into the flake
Exit: the KVM VM reflects the daily desktop/dev workflow well enough for user review

### P1 [BL-006] Virtualization/nested virtualization parity
Owner: coding agent
Next: enable nested KVM and prove the VM can run libvirt workloads
Exit: a nested VM or equivalent virtualization task runs inside the replica

## Completed This Session

- [BL-003] Flake skeleton using nixos-26.05
- [BL-004] Base bootable NixOS KVM VM (`ff-nixos-replica-vm`)

## Queue Rules

- Keep this file short.
- List only active, open work.
- Remove completed items immediately.
- Every active item must reference a backlog ID like `[BL-XXX]`.
- Include owner, next action, and exit criteria when items exist.
