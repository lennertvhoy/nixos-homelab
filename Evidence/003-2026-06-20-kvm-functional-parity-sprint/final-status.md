# BL-007 through BL-012 Sprint Final Status

**Date:** 2026-06-20
**Branch:** `bl007-012-kvm-functional-parity-sprint`
**Scope:** Containers, remote access, gaming/media, agent tooling, VM launch ergonomics, and migration parity dashboard for the NixOS KVM replica.

## Closure Status

| Workstream | Status | Evidence |
|---|---|---|
| BL-007 Containers / Podman / Docker parity | **proven** | `containers-proof.md` |
| BL-008 Tailscale / private remote access | **manual-auth-needed** | `remote-proof.md` |
| BL-009 Gaming / Steam / Flatpak / media baseline | **partial** | `gaming-media-proof.md` |
| BL-010 Agent / dev workflow parity inventory | **partial** | `agent-tooling-proof.md` |
| BL-011 VM launch ergonomics / reproducibility | **proven** | `launch-scripts-proof.md` |
| BL-012 Parity gap matrix / migration dashboard | **proven** | `parity-matrix-summary.md`, `docs/PARITY_MATRIX.md` |

## Overall Migration Status

**Still blocked.** The replica is now a credible daily-driver parity candidate
for non-GPU, container-based, and remote-access workflows, but bare-metal
migration cannot proceed until the user tests and approves the VM, resolves
manual-auth items, and unblocks backups/rollback.

## What Was Added

- `modules/containers/podman.nix`
- `modules/remote/tailscale.nix`
- `modules/gaming/default.nix`
- `modules/devtools/agents.nix`
- `scripts/run-vm-desktop.sh`
- `scripts/run-vm-nested.sh`
- `scripts/run-vm-ssh.sh`
- `scripts/run-vm-headless.sh`
- `docs/PARITY_MATRIX.md`
- `docs/superpowers/plans/2026-06-20-kvm-functional-parity-sprint.md`
- `.gitignore` exception so the launch scripts are tracked.
- `hosts/ff-nixos-replica-vm/default.nix` imports the four new modules.

## What Was Not Added

- No secrets, credentials, SSH keys, browser profiles, API keys, tokens, or
  `.env` files.
- No bare-metal activation or `ff-baremetal` changes.
- No `nixos-anywhere` deployment.
- No Tailscale auth key or automated tailnet join.
- No proprietary AI CLI installers or auth tokens.

## Verification Summary

- `python3 scripts/check_state_docs.py --bootstrap-gate` ✅
- `nix flake check` ✅
- `nix run nixpkgs#nixos-rebuild -- build-vm --flake .#ff-nixos-replica-vm` ✅
- VM booted to GDM with user `ff` ✅
- Inside VM:
  - `podman run hello-world` ✅
  - `docker run hello-world` (podman alias) ✅
  - Bind mount, published port, `podman-compose` ✅
  - `tailscaled` active, `tailscale status` = `Logged out.` ✅
  - `flatpak --version`, `steam` present, `vlc --version` ✅
  - `node`, `npm`, `python3`, `git`, `gh`, `rustc`, `cargo` ✅
  - `/dev/kvm` present, nested virt groups intact ✅

## Runtime Status

The replica VM was left running after verification (VNC `:1`, SSH
`localhost:2222`, monitor `/tmp/vm-monitor-nested.sock`) for human review. It
can be shut down cleanly from the QEMU monitor or by running `poweroff` inside
the VM.

## Evidence Files

1. `preflight.md`
2. `build-summary.md`
3. `build-log.txt`
4. `vm-proof.png`
5. `containers-proof.md`
6. `remote-proof.md`
7. `gaming-media-proof.md`
8. `agent-tooling-proof.md`
9. `launch-scripts-proof.md`
10. `parity-matrix-summary.md`
11. `optional-blockers.md`
12. `final-status.md`

## Next Recommended Action

1. Human review of the KVM replica via VNC `:1` or SSH `localhost:2222`.
2. Add the Flathub remote and test Steam in a graphical session.
3. Authenticate Tailscale with `sudo tailscale up`.
4. Resolve manual-auth and blocked items in `docs/PARITY_MATRIX.md` before
   scheduling BL-013 (installation media / rollback planning).
