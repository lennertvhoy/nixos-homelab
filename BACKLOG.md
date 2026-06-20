# BACKLOG - Strategic Roadmap

**Product:** NixOS Homelab
**Execution Mode:** bootstrap
**Updated At:** 2026-06-20

## Purpose

This backlog tracks the migration from the current Fedora Linux 44 Workstation
setup to a fully declarative NixOS configuration. Each item has a stable ID
referenced from `NEXT_ACTIONS.md`.

## NOW

- [BL-007] Containers/Podman/Docker parity: rootless Podman, Docker compatibility.

## NEXT

- [BL-008] Tailscale/remote-access parity: mesh VPN, RDP/SSH remote access workflows.
- [BL-009] Gaming/Steam/Proton/Gamescope feasibility and parity in the VM.
- [BL-009] Gaming/Steam/Proton/Gamescope feasibility and parity in the VM.
- [BL-010] Homeops/StateDD/control-plane parity: automation, state checks, agent workflows.
- [BL-011] User acceptance checklist: you use the KVM replica and approve parity.
- [BL-012] Prepare bare-metal deployment path: only after BL-011 approval.

## DONE

- [BL-001] Capture the current Fedora baseline (packages, Flatpaks, dconf, dotfiles, services).
- [BL-002] Architecture lock + KVM parity spec (flake-first, nixos-anywhere later, bare metal blocked).
- [BL-003] Create the flake skeleton using NixOS 26.05 (`flake.nix`, `hosts/`, `modules/`, `home/`, `secrets/`).
- [BL-004] Build the base bootable NixOS KVM VM (`ff-nixos-replica-vm`) with GNOME, user `ff`, and dev tools.
- [BL-005] Desktop/dev parity: GNOME settings, browser defaults, shell config, and essential GUI apps.
- [BL-006] Virtualization/nested virtualization parity: libvirt, qemu, nested KVM proven inside the replica.

## LATER

- [BL-013] Create NixOS installation media and plan migration strategy.
- [BL-014] Migrate the physical host from Fedora to NixOS.
- [BL-015] Set up flake inputs lock pinning and CI/build checks.
- [BL-016] Document recovery, rollback, and agent-editing procedures.

## WATCHLIST

- Imperative drift on the Fedora host while the flake is being built.
- Gaming/GPU passthrough feasibility inside a VM.
- Unverified hardware assumptions about ff-fedora.
- Need to make nested-virt CPU passthrough (`-cpu host`) reproducible without
  manually passing `QEMU_OPTS`.
