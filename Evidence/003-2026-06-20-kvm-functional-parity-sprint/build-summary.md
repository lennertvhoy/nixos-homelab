# Build Summary (BL-007 through BL-012 Sprint)

**Date:** 2026-06-20
**Host:** `ff-fedora`
**Flake output:** `.#ff-nixos-replica-vm`
**Branch:** `bl007-012-kvm-functional-parity-sprint`

## Commands Run

```bash
python3 scripts/check_state_docs.py --bootstrap-gate
nix flake check
nix run nixpkgs#nixos-rebuild -- build-vm --flake .#ff-nixos-replica-vm
```

All three commands succeeded.

## State-Doc Check

```text
PASSED: All state documentation checks passed
```

## flake check

```text
all checks passed!
```

## build-vm

```text
Done. The virtual machine can be started by running /nix/store/rhag75zsikv0g73b97gas3996r2vm43i-nixos-vm/bin/run-ff-nixos-replica-vm-vm
```

The build downloaded ~997 MiB and unpacked ~4.1 GiB, including the new
Podman/Buildah/Skopeo stack, Tailscale, Steam runtime, Flatpak, VLC, Rust
 toolchain, and media/GPU diagnostic tools.

## Notable Changes in This Build

- `modules/containers/podman.nix`: rootless Podman, Docker compatibility, compose tools.
- `modules/remote/tailscale.nix`: Tailscale daemon and firewall rules.
- `modules/gaming/default.nix`: Steam, Flatpak, media/GPU diagnostic tools.
- `modules/devtools/agents.nix`: Node.js, Python, Rust, git, gh.
- `scripts/run-vm-{desktop,nested,ssh,headless}.sh`: reproducible launch helpers.
- `hosts/ff-nixos-replica-vm/default.nix`: imports the four new modules.

## VM Launch for Verification

```bash
cd /home/ff/Documents/Projects/nixos-homelab
./scripts/run-vm-nested.sh
```

This forwards host port 2222 to guest port 22 and exposes the VM on VNC `:1`.
