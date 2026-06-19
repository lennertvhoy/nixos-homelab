# BACKLOG - Strategic Roadmap

**Product:** NixOS Homelab
**Execution Mode:** bootstrap
**Updated At:** 2026-06-19

## Purpose

This backlog tracks the migration from the current Fedora Linux 44 Workstation
setup to a fully declarative NixOS configuration. Each item has a stable ID
referenced from `NEXT_ACTIONS.md`.

## NOW

- [BL-001] Capture the current Fedora baseline (packages, Flatpaks, dconf, dotfiles, services).
- [BL-002] Design the NixOS flake structure (`flake.nix`, `hosts/`, `home/`, `modules/`, `pkgs/`, `lib/`).
- [BL-003] Install the Nix package manager on Fedora to evaluate configurations without installing NixOS.

## NEXT

- [BL-004] Port essential system packages and services to the NixOS flake.
- [BL-005] Port GNOME desktop settings and keybindings to home-manager.
- [BL-006] Port gaming stack (Steam, Gamescope, Proton, Lutris, emulators).
- [BL-007] Define hardware configuration for ff-fedora (GPU, disk, network, bootloader).
- [BL-008] Build and test the configuration in a VM before touching physical hardware.

## LATER

- [BL-009] Create NixOS installation media and plan migration strategy.
- [BL-010] Migrate the physical host from Fedora to NixOS.
- [BL-011] Set up flake inputs lock pinning and CI/build checks.
- [BL-012] Document recovery, rollback, and agent-editing procedures.

## WATCHLIST

- Imperative drift on the Fedora host while the flake is being built.
- Over-scoping the first flake; start minimal and expand.
- Unverified hardware assumptions about ff-fedora.
