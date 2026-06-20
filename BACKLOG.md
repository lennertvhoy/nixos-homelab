# BACKLOG - Strategic Roadmap

**Product:** NixOS Homelab
**Execution Mode:** bootstrap
**Updated At:** 2026-06-20

## Purpose

This backlog tracks the migration from the current Fedora Linux 44 Workstation
setup to a fully declarative NixOS configuration. Each item has a stable ID
referenced from `NEXT_ACTIONS.md`.

## NOW

- [BL-008] Tailscale/remote-access parity: daemon configured; requires manual auth.
- [BL-009] Gaming/Steam/Flatpak/media parity: package baseline present; requires Flathub config and GPU validation.
- [BL-010] Agent/dev workflow parity: open-source runtimes present; proprietary AI CLIs need manual install/auth.

## NEXT

- [BL-013] Backup target, rollback procedure, and NixOS installation media.
- [BL-014] Migrate the physical host from Fedora to NixOS (only after BL-011 approval).
- [BL-015] Set up flake inputs lock pinning and CI/build checks.
- [BL-016] Document recovery, rollback, and agent-editing procedures.

## DONE

- [BL-001] Capture the current Fedora baseline (packages, Flatpaks, dconf, dotfiles, services).
- [BL-002] Architecture lock + KVM parity spec (flake-first, nixos-anywhere later, bare metal blocked).
- [BL-003] Create the flake skeleton using NixOS 26.05 (`flake.nix`, `hosts/`, `modules/`, `home/`, `secrets/`).
- [BL-004] Build the base bootable NixOS KVM VM (`ff-nixos-replica-vm`) with GNOME, user `ff`, and dev tools.
- [BL-005] Desktop/dev parity: GNOME settings, browser defaults, shell config, and essential GUI apps.
- [BL-006] Virtualization/nested virtualization parity: libvirt, qemu, nested KVM proven inside the replica.
- [BL-007] Containers/Podman/Docker parity: rootless Podman, Docker compatibility, bind mounts, ports, compose proven.
- [BL-011] VM launch ergonomics and reproducibility: tracked launch scripts for desktop, nested-virt, SSH, and headless modes.
- [BL-012] Parity gap matrix and migration dashboard: `docs/PARITY_MATRIX.md` published.

## WATCHLIST

- Imperative drift on the Fedora host while the flake is being built.
- Gaming/GPU passthrough feasibility inside a VM and on bare metal.
- Unverified hardware assumptions about ff-fedora.
- Nested-virt CPU passthrough (`-cpu host`) is now reproducible via `scripts/run-vm-nested.sh`.
- Bare-metal migration remains blocked until user-approved functional parity.
