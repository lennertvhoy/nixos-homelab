# Product Reframe Evidence

**Date:** 2026-06-20

## Old framing

The repository was described as a "declarative NixOS migration project" whose primary goal was to replace the current Fedora Linux 44 Workstation setup with a NixOS configuration. Migration parity, user acceptance, and bare-metal activation were the dominant narrative.

## New framing

The repository is now described as **Lennert's NixOS Edition**: a shareable, flake-first NixOS configuration for a reproducible dev/AI/homelab workstation. The KVM demo host is the primary public entrypoint. Bare-metal activation is a guarded future option, not the current product goal.

## Files changed to encode the new framing

| File | Change |
| --- | --- |
| `README.md` | Rewritten to answer the 12 required questions; focuses on shareability and KVM demo |
| `docs/PRODUCT_VISION.md` | New: one-sentence goal, guiding principles, target audience, success criteria |
| `docs/SHAREABILITY_MATRIX.md` | New: separates shareable now / manual-private / partial-later / guarded |
| `docs/SECRETS_AND_PERSONAL_STATE.md` | New: explicit boundary of what never belongs in the repo |
| `docs/TRY_IT_IN_KVM.md` | New: step-by-step guide for another technical user to build and run the VM |
| `docs/PARITY_MATRIX.md` | Updated: reframed as a functional feature dashboard, not a migration go/no-go dashboard |
| `STATUS.md` | Updated: project state is now `shareable_nixos_edition_foundation` |
| `PROJECT_STATE.yaml` | Updated: product name, type, truth summary, architecture lock, shareability section |
| `NEXT_ACTIONS.md` | Updated: active work reflects reframe completion and next cleanup items |
| `BACKLOG.md` | Updated: purpose and items reframed around shareable NixOS Edition |
| `docs/EVIDENCE_LOG.md` | Updated: added EV-2026-06-20-004 entry |

## Preserved from BL-007 to BL-012

- `modules/containers/podman.nix`
- `modules/remote/tailscale.nix`
- `modules/gaming/default.nix`
- `modules/devtools/agents.nix`
- `modules/devtools/common.nix`
- `modules/desktop/gnome.nix`
- `modules/virtualization/kvm.nix`
- `scripts/run-vm-desktop.sh`
- `scripts/run-vm-nested.sh`
- `scripts/run-vm-ssh.sh`
- `scripts/run-vm-headless.sh`
- `hosts/ff-nixos-replica-vm/default.nix`
- `Evidence/003-2026-06-20-kvm-functional-parity-sprint/`

## Hard rules honored

- NixOS and flakes remain the build system.
- Fedora is no longer framed as the ongoing direction.
- Bare-metal activation remains guarded.
- No secrets, SSH keys, API tokens, browser profiles, cookies, Tailscale state, `.env` files, or private credentials were copied.
