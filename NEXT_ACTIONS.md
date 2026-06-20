# NEXT_ACTIONS - Active Execution Queue

**Updated At:** 2026-06-20 21:35 CEST
**Execution Mode:** bootstrap
**Max Items:** 10

## Active Work

### P0 [BL-011] Human acceptance testing of the KVM replica
Owner: user (Lennert)
Next: Log in to the running VM via VNC `:1` or SSH `localhost:2222` and exercise daily workflows.
Exit: User confirms whether the replica is acceptable as a migration target.

### P1 [BL-008] Tailscale manual authentication
Owner: user
Next: Inside the VM, run `sudo tailscale up` and authenticate in a browser.
Exit: `tailscale status` shows the node as connected.

### P1 [BL-009] Steam / Flatpak graphical validation
Owner: coding agent (after user request)
Next: Add Flathub remote and launch Steam in a graphical session.
Exit: Steam starts and a non-GPU game or menu is reachable.

### P1 [BL-013] Backup target and rollback planning
Owner: coding agent / CTO
Next: Define backup target, restore procedure, and create NixOS installation media.
Exit: A rollback plan and bootable installer exist.

## Completed This Session

- [BL-007] Containers/Podman/Docker parity
- [BL-011] VM launch ergonomics and reproducibility
- [BL-012] Parity gap matrix and migration dashboard

## Queue Rules

- Keep this file short.
- List only active, open work.
- Remove completed items immediately.
- Every active item must reference a backlog ID like `[BL-XXX]`.
- Include owner, next action, and exit criteria when items exist.
