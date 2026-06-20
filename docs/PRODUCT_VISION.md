# Product Vision: Lennert's NixOS Edition

**One-sentence goal:** A clean, reproducible, demoable, and shareable NixOS-based Linux system configuration that others can clone, build, inspect, and run in a VM — without Lennert's private state or hardware.

## What this is

This repository is the foundation of a NixOS Edition: a flake-first, declarative operating-system configuration aimed at technical users who want a reproducible dev/AI/homelab workstation. It is not merely a private migration helper for one Fedora host, and it is not a finished Linux distribution. It sits in the middle: a public, version-controlled NixOS system that can be demonstrated in KVM and later activated on bare metal when the owner explicitly chooses.

## What this is not

- **Not a Fedora migration script.** Fedora was the starting reference, not the destination.
- **Not a generic NixOS installer.** It is an opinionated configuration for a specific use case.
- **Not a finished product.** The foundation is real and the VM demo works, but gaming/GPU validation, backup/rollback, and bare-metal activation are still guarded or incomplete.
- **Not a secrets vault.** No private credentials, keys, tokens, browser profiles, or personal files live in the flake.

## Guiding principles

1. **NixOS first.** The system is built with NixOS flakes and evaluated with `nix flake check` / `nixos-rebuild`.
2. **KVM validation first.** Every shareable change must build and run inside `ff-nixos-replica-vm` before it is considered safe.
3. **Public/private separation.** Shareable modules, hosts, and docs are cleanly separated from Lennert-private setup.
4. **No fake completeness.** Claims are tied to evidence. Partial features are labeled partial.
5. **Bare-metal activation is guarded.** Physical installation is opt-in, manual, and requires explicit human approval.

## Target audience

- **Primary:** Lennert, as the author and daily driver.
- **Secondary:** Technical users who want a working NixOS workstation reference they can run in a VM.
- **Tertiary:** AI coding agents that extend the configuration declaratively.

## Success criteria

- A new user can clone the repo, run `make build-vm`, and boot a working GNOME desktop in KVM.
- The flake evaluates with `nix flake check` on any Linux system with Nix installed.
- No private credentials are required to build or run the VM.
- The shareable/partial/private boundary is documented and machine-checkable.
- Bare-metal activation cannot happen by accident.

## Current stage

**Shareable foundation.** The flake builds, the VM boots, the desktop and dev workflow are present, containers work, Tailscale is ready for manual auth, and nested virtualization is proven. The next stage is hardening the shareability boundary and completing the remaining partial work.
