# NixOS Homelab Status

**Updated At:** 2026-06-20 00:15 CEST
**Execution Mode:** bootstrap
**Project State:** base_vm_built
**Public URL:** not configured

## Snapshot

- Repository initialized from StateDD Template at `/home/ff/Documents/Projects/nixos-homelab`.
- Current host is Fedora Linux 44 Workstation (GNOME 50.2, Wayland, kernel 7.0.12-201.fc44).
- Nix 2.34.7 installed with user approval; flakes and nix-command enabled.
- Flake skeleton exists and is pinned to `nixos-26.05`.
- Base bootable NixOS KVM VM (`ff-nixos-replica-vm`) builds and boots to the GDM login screen.
- Evidence of the booted VM is captured in `Evidence/2026-06-19-nixos-base-vm-boot/`.
- Project is a NixOS KVM replica and parity-proving project; bare-metal migration is blocked until functional parity is user-approved.

## Immediate Priorities

1. Close BL-004 and update active queue.
2. Begin BL-005 desktop/dev parity (GNOME settings, browser, shell, dotfiles).
3. Keep the flake evaluable after each change.

## Active Blockers

- None.

## Notes

- Keep `STATUS.md` short; detailed facts live in `PROJECT_STATE.yaml`.
- Evidence artifacts live under `Evidence/<number>-<date>-<slug>/`.
