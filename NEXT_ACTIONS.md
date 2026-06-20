# NEXT_ACTIONS - Active Execution Queue

**Updated At:** 2026-06-20
**Execution Mode:** bootstrap
**Max Items:** 10

## Active Work

### P0 [BL-013] Complete shareable NixOS Edition reframe and verify VM build
Owner: coding agent
Next: Run `make check`, `make build-vm`, and VM smoke tests; commit and push the reframe branch.
Exit: `nix flake check` passes, VM boots, SSH localhost:2222 works, worktree is clean, branch is pushed.

### P1 [BL-009] Gaming/media shareability cleanup
Owner: coding agent (after reframe)
Next: Add Flathub remote declaratively or document the manual step; clarify GPU limitations in `docs/PARITY_MATRIX.md`.
Exit: A new user can see clearly what gaming features work in KVM and what requires bare metal.

### P1 [BL-010] Agent tooling shareability cleanup
Owner: coding agent (after reframe)
Next: Document how proprietary AI CLIs are installed manually; keep open-source runtimes in the flake.
Exit: `docs/SHAREABILITY_MATRIX.md` and `docs/PARITY_MATRIX.md` accurately describe the partial state.

### P2 [BL-014] Backup target, rollback procedure, and NixOS installation media
Owner: coding agent / CTO
Next: Define backup target, restore procedure, and create NixOS installation media.
Exit: A rollback plan and bootable installer exist before bare-metal activation is discussed.

## Completed This Session

- [BL-007] Containers/Podman/Docker parity
- [BL-011] VM launch ergonomics and reproducibility
- [BL-012] Parity gap matrix and migration dashboard
- Product framing correction: README, PRODUCT_VISION, SHAREABILITY_MATRIX, SECRETS_AND_PERSONAL_STATE, TRY_IT_IN_KVM

## Queue Rules

- Keep this file short.
- List only active, open work.
- Remove completed items immediately.
- Every active item must reference a backlog ID like `[BL-XXX]`.
- Include owner, next action, and exit criteria when items exist.
