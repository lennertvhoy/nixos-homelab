# ADR-0002: Flake-first NixOS KVM replica before bare-metal migration

**Status:** accepted
**Date:** 2026-06-19
**Author:** agent / human

## Context

The project must replace a Fedora Linux 44 Workstation with a declarative NixOS
configuration. Several deployment strategies are possible, including direct
bare-metal installation, remote installation via `nixos-anywhere`, or proving
the configuration inside a VM first.

## Decision

We will:

1. Treat the project as a **NixOS KVM replica and parity-proving project**, not
   a migration project, until functional parity is proven.
2. Use a **flake-first** architecture with `flake.nix` as the source of truth.
3. Pin to **NixOS 26.05 "Yarara"** stable, the current supported stable release
   as of June 2026.
4. Build and validate the configuration inside a **KVM/libvirt VM**
   (`ff-nixos-replica-vm`) before any bare-metal work.
5. Use **Home Manager as a NixOS module** for the user environment.
6. Use **disko** for declarative disk layout, first in the VM, later for bare
   metal.
7. Reserve **`nixos-anywhere` for later deployment** after the flake is trusted.
8. Block bare-metal migration until the user approves functional parity.

## Consequences

- The first milestone (BL-004) is a **base bootable VM**, not the parity
  replica.
- Gaming, Tailscale, Flatpak equivalents, secrets, and remote access are
  intentionally excluded from BL-004.
- `ff-baremetal` remains a placeholder host with no actionable disk/bootloader
  plan.
- Evidence must be collected from the VM before any migration step.

## Alternatives Considered

- **Direct bare-metal install with `nixos-anywhere`**: Rejected. Too risky
  without proving the flake first.
- **NixOS 24.11 stable**: Rejected. Superseded by NixOS 26.05; 24.11/25.11 are
  deprecated or near end-of-life.
- **Home Manager standalone**: Rejected. Using it as a NixOS module fits the
  "one repo owns the machine" model.

## Related

- Backlog items: BL-002, BL-003, BL-004, BL-011, BL-012
- Evidence: `Evidence/2026-06-19-flake-first-kvm-replica-design/`
- Design doc: `docs/superpowers/specs/2026-06-19-flake-first-nixos-kvm-design.md`
