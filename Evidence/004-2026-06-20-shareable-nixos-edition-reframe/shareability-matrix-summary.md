# Shareability Matrix Summary

**Date:** 2026-06-20

The full matrix lives in `docs/SHAREABILITY_MATRIX.md`. This evidence file records the final state after the reframe.

## Shareable now

- Flake structure and locked inputs
- KVM demo host `ff-nixos-replica-vm`
- Desktop baseline (GNOME, browsers, terminal)
- Dev tools and shell workflow
- Rootless Podman + Docker compatibility
- VM launch scripts (desktop, nested, SSH, headless)
- Nested KVM virtualization stack
- Public docs (README, PRODUCT_VISION, TRY_IT_IN_KVM, SECRETS_AND_PERSONAL_STATE, SHAREABILITY_MATRIX, PARITY_MATRIX)
- Makefile demo entrypoints (`make check`, `make build-vm`, `make run-vm`, `make run-vm-nested`, `make run-vm-ssh`, `make run-vm-headless`)

## Manual / private

- Tailscale login (`sudo tailscale up`)
- GitHub CLI auth (`gh auth login`)
- SSH keys
- Browser profiles, passwords, extensions
- Cloud credentials
- AI service auth
- Homelab endpoints
- Personal files

## Partial / later

- Gaming/GPU validation (packages present, real performance needs bare metal)
- Steam runtime validation
- Flathub remote setup
- Proprietary AI CLIs
- Sunshine / Moonlight
- Backup / restore procedure
- User acceptance

## Guarded

- Bare-metal host `ff-baremetal`
- `nixos-anywhere`
- Disk formatting
- Destructive install paths

## Verification

The shareable foundation was verified in this session by:

- `python3 scripts/check_state_docs.py --bootstrap-gate` passing
- `nix flake check` passing
- `nixos-rebuild build-vm --flake .#ff-nixos-replica-vm` succeeding
- VM booting via `./scripts/run-vm-nested.sh`
- SSH login on `localhost:2222` succeeding
- `nixos-version`, `podman --version`, and `tailscale --version` returning expected versions inside the VM
