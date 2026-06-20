# NEXT_ACTIONS - Active Execution Queue

**Updated At:** 2026-06-20 14:10 CEST
**Execution Mode:** bootstrap
**Max Items:** 10

## Active Work

### P0 [BL-006] Virtualization/nested virtualization parity
Owner: coding agent
Next: enable nested KVM and prove the VM can run libvirt workloads
Exit: a nested VM or equivalent virtualization task runs inside the replica

### P1 [BL-007] Containers/Podman/Docker parity
Owner: coding agent
Next: configure rootless Podman and Docker compatibility in the flake
Exit: podman run hello-world succeeds inside the replica

## Completed This Session

- [BL-005] Desktop/dev parity for the NixOS KVM replica

## Queue Rules

- Keep this file short.
- List only active, open work.
- Remove completed items immediately.
- Every active item must reference a backlog ID like `[BL-XXX]`.
- Include owner, next action, and exit criteria when items exist.
