# NEXT_ACTIONS - Active Execution Queue

**Updated At:** 2026-06-19 23:35 CEST
**Execution Mode:** bootstrap
**Max Items:** 10

## Active Work

### P0 [BL-001] Capture current Fedora baseline
Owner: coding agent
Next: write a bootstrap inventory script that records RPM packages, Flatpak apps, dconf settings, running user services, and important dotfiles
Exit: machine-readable inventory files exist under `docs/evidence/2026-06-19-fedora-baseline/`

### P0 [BL-002] Design NixOS flake structure
Owner: coding agent + human review
Next: present a proposed directory layout and module boundaries for the ff-fedora host
Exit: design is recorded in `docs/adr/0001-nixos-flake-structure.md` and approved by the human

### P1 [BL-003] Install Nix package manager for evaluation
Owner: coding agent
Next: install the official Nix package manager on Fedora (single-user or determinate nix) and verify `nix --version`
Exit: `nix --version` runs successfully and is recorded in `PROJECT_STATE.yaml`

## Queue Rules

- Keep this file short.
- List only active, open work.
- Remove completed items immediately.
- Every active item must reference a backlog ID like `[BL-001]`.
- Include owner, next action, and exit criteria when items exist.
