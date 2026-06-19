# NixOS Homelab Status

**Updated At:** 2026-06-19 23:45 CEST
**Execution Mode:** bootstrap
**Project State:** architecture_locked
**Public URL:** not configured

## Snapshot

- Repository initialized from StateDD Template at `/home/ff/Documents/Projects/nixos-homelab`.
- Current host is Fedora Linux 44 Workstation (GNOME 50.2, Wayland, kernel 7.0.12-201.fc44).
- Goal: build a declarative, Git-tracked, AI-editable NixOS configuration that replicates this workstation in KVM first.
- System baseline captured: RPM packages, Flatpak apps, display scaling, gaming stack, shell environment.
- Nix tooling is not installed; architecture is now locked.
- Project is a NixOS KVM replica and parity-proving project; bare-metal migration is blocked until functional parity is user-approved.

## Immediate Priorities

1. Create flake skeleton (`flake.nix`, `hosts/`, `modules/`, `home/`) pinned to `nixos-26.05`.
2. Build the base bootable NixOS KVM VM (`ff-nixos-replica-vm`).
3. Do not install Nix on Fedora without explicit approval.

## Active Blockers

- None.

## Notes

- Keep `STATUS.md` short; detailed facts live in `PROJECT_STATE.yaml`.
- Evidence artifacts live under `Evidence/<number>-<date>-<slug>/`.
