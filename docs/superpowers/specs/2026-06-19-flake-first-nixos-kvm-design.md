# NixOS Flake-First KVM Replica Design

**Date:** 2026-06-19
**Status:** Approved with corrections
**Author:** agent / human CTO

## Goal

Lock the architecture for the `nixos-homelab` project: a flake-first, full NixOS
system configuration proven first inside KVM, with bare-metal migration
explicitly blocked until user-approved functional parity is demonstrated.

## Architecture Lock

- The project is **not a NixOS migration project yet**. It is a **NixOS KVM
  replica and parity-proving project**.
- **Bare-metal migration remains blocked** until user-approved functional parity
  is proven in KVM.
- The canonical target is a flake-defined NixOS KVM replica of the current
  source Fedora workstation.
- **`nixos-anywhere` is allowed only as a later deployment mechanism**, not as
  the first implementation path.
- Functional parity is the migration gate. Performance degradation inside KVM is
  acceptable; missing workflows are not.
- The flake pins to **NixOS 26.05 "Yarara"** stable, the current supported
  stable release as of June 2026.

## Repository Structure

```text
nixos-homelab/
  flake.nix
  flake.lock
  hosts/
    ff-nixos-replica-vm/
      default.nix
      hardware.nix
      disko.nix
    ff-baremetal/
      default.nix
      hardware.nix
      disko.nix
  modules/
    desktop/
    devtools/
    gaming/
    virtualization/
    containers/
    networking/
    remote-access/
    state-dd/
  home/
    ff/
      home.nix
  secrets/
    README.md
```

## Host Layout

| Host | Purpose | State |
|---|---|---|
| `ff-nixos-replica-vm` | KVM proving ground; base VM then parity replica | First implementation target |
| `ff-baremetal` | Future physical workstation | Placeholder only; no actionable disk/bootloader plan |

## Module Boundaries

- `desktop/gnome.nix` — GNOME Shell, Wayland, base desktop apps, fonts.
- `devtools/common.nix` — git, vim, ripgrep, fd, fzf, shell config.
- `gaming/steam.nix` — Steam, Gamescope, Proton support. Placeholder; not
  enabled in the base VM.
- `virtualization/kvm.nix` — libvirt, QEMU guest agent, nested virtualization
  support.
- `containers/podman.nix` — Podman/Docker tooling. Placeholder.
- `networking/tailscale.nix` — Tailscale mesh VPN. Placeholder.
- `remote-access/rdp.nix` — RDP/VNC/remote access. Placeholder.
- `state-dd/` — StateDD workflow helpers.

## Milestone Sequence

| ID | Milestone | Notes |
|---|---|---|
| BL-001 | Fedora baseline inventory | Already captured; durable artifacts under `Evidence/`. |
| BL-002 | Architecture lock + KVM parity spec | This design. |
| BL-003 | Flake skeleton using nixos-26.05 | `flake.nix`, inputs, empty modules. |
| BL-004 | Base bootable NixOS KVM VM | **Not the parity VM**; proves boot + GNOME + shell + dev tools. |
| BL-005 | Desktop/dev parity | Full GNOME/dconf, browser, dev tools. |
| BL-006 | Virtualization/nested virtualization parity | libvirt, nested KVM. |
| BL-007 | Containers/Podman/Docker parity | Podman rootless, Docker compat. |
| BL-008 | Tailscale/remote-access parity | Mesh VPN, RDP/SSH access. |
| BL-009 | Gaming/Steam/Proton/Gamescope parity | Feasibility and parity in VM. |
| BL-010 | Homeops/StateDD/control-plane parity | Automation, state checks. |
| BL-011 | User acceptance checklist | You use it; only then proceed. |
| BL-012 | Prepare bare-metal deployment path | Only after BL-011 approval. |

## First VM Scope (BL-004 Base Bootable VM)

Enabled:

- NixOS 26.05 stable with systemd-boot.
- GNOME + Wayland.
- User `ff` with Home Manager as a NixOS module.
- Bash shell and basic CLI tools.
- Dev tools: git, vim, ripgrep, fd, fzf.
- Firefox.
- QEMU guest agent and SPICE/QXL display.

Deliberately disabled:

- Steam / gaming stack.
- Tailscale.
- sops-nix secrets.
- Flatpak app ports.
- Bare-metal disk config.
- Nested virtualization (may be enabled later).

## Evidence Convention

- Artifacts live under project-root `Evidence/<next-number>-<date>-<slug>/`.
- Each user-facing claim requires a dated artifact referenced from
  `EVIDENCE_LOG.md`.
- First required artifact: screenshot of the BL-004 VM booted to GNOME desktop.

## Validation Policy

- Do not silently install Nix on the Fedora host.
- If Nix is not installed, stop after writing architecture/spec and mark flake
  build validation as pending, or ask for explicit approval before installing
  Nix tooling.
- No host mutations without recording the reason in `WORKLOG.md`.

## Related

- ADR: `docs/adr/0002-flake-first-kvm-replica-architecture.md`
- Backlog: `BACKLOG.md`
- State: `PROJECT_STATE.yaml`, `PROJECT_DNA.yaml`
