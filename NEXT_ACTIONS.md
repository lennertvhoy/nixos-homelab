# NEXT_ACTIONS - Active Execution Queue

**Updated At:** 2026-06-19 23:50 CEST
**Execution Mode:** bootstrap
**Max Items:** 10

## Active Work

### P0 [BL-002] Architecture lock + KVM parity spec
Owner: coding agent
Next: write ADR, design spec, and update state files with the approved flake-first/KVM-first architecture
Exit: `docs/adr/0002-flake-first-kvm-replica-architecture.md` and `docs/superpowers/specs/2026-06-19-flake-first-nixos-kvm-design.md` exist; state files reflect the architecture lock

### P0 [BL-003] Flake skeleton using nixos-26.05
Owner: coding agent
Next: create `flake.nix`, `flake.lock`, and empty module/host/home directories pinned to NixOS 26.05
Exit: `nix flake check` evaluates without errors (Nix must be installed or validation deferred)

### P1 [BL-004] Base bootable NixOS KVM VM
Owner: coding agent
Next: define `hosts/ff-nixos-replica-vm/` with GNOME, user `ff`, Home Manager, and dev tools; build a bootable VM
Exit: VM boots to GNOME desktop and evidence is captured in `Evidence/`

## Queue Rules

- Keep this file short.
- List only active, open work.
- Remove completed items immediately.
- Every active item must reference a backlog ID like `[BL-XXX]`.
- Include owner, next action, and exit criteria when items exist.
