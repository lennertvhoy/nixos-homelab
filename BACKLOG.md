# BACKLOG - Strategic Roadmap

**Product:** Lennert's NixOS Edition
**Execution Mode:** bootstrap
**Updated At:** 2026-06-20

## Purpose

This backlog tracks the evolution of a shareable, flake-first NixOS configuration. The project is no longer framed as a Fedora migration candidate; it is a NixOS Edition foundation validated in KVM, with bare-metal activation guarded until explicit human approval.

## NOW

- [BL-013] Shareable NixOS Edition reframe: correct product framing across docs and state files while preserving BL-007 to BL-012 work.
- [BL-008] Tailscale/remote-access: daemon configured; requires manual auth.
- [BL-009] Gaming/Steam/Flatpak/media: package baseline present; requires Flathub config and GPU validation.
- [BL-010] Agent/dev workflow: open-source runtimes present; proprietary AI CLIs need manual install/auth.

## NEXT

- [BL-014] Backup target, rollback procedure, and NixOS installation media.
- [BL-015] Set up flake inputs lock pinning and CI/build checks.
- [BL-016] Document recovery, rollback, and agent-editing procedures.
- [BL-017] Guarded bare-metal activation (only after explicit human approval).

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
- Bare-metal activation remains guarded until explicit human approval.
