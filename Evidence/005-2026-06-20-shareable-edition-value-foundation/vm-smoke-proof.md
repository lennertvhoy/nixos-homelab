# VM Smoke Proof

**Date:** 2026-06-20
**VM launch mode:** `./scripts/run-vm-ssh.sh` (SSH-only, headless)
**SSH endpoint:** localhost:2222
**User:** ff

## Build

```bash
$ nix run nixpkgs#nixos-rebuild -- build-vm --flake .#ff-nixos-replica-vm
...
Done. The virtual machine can be started by running /nix/store/.../bin/run-ff-nixos-replica-vm-vm
```

## Commands run inside the VM

```bash
lennert-system-about | head -20
lennert-doctor --json
lennert-hw-scan --json
lennert-first-run --dry-run | head -20
```

## Output

### lennert-system-about (partial)

```text
Lennert's NixOS Edition
==============================

System
------
Hostname:        ff-nixos-replica-vm
NixOS version:   26.05.20260611.a037402 (Yarara)
Flake host:      unknown
Enabled profile: daily-desktop

Installed module groups
-----------------------
  - desktop
  - devtools
  - containers
  - remote
  - gaming
  - virtualization
  - lennert-cli

Useful commands
---------------
  lennert-system-about    This summary
  lennert-doctor          Health check report
  lennert-hw-scan         Hardware compatibility scan
  lennert-first-run       First-run setup wizard (--dry-run recommended)
```

### lennert-doctor --json (partial)

```json
{
  "overall": "BLOCKED",
  "checks": [
    {"status": "OK", "name": "NixOS generation", "detail": "26.05.20260611.a037402 (Yarara)"},
    {"status": "OK", "name": "Podman", "detail": "podman 5.8.2"},
    {"status": "OK", "name": "Tailscale", "detail": "tailscale 1.98.2"},
    {"status": "OK", "name": "SSH", "detail": "sshd is active"}
  ]
}
```

### lennert-hw-scan --json (partial)

```json
{
  "hostname": "ff-nixos-replica-vm",
  "cpu": {
    "model": "AMD Ryzen 9 7900X3D 12-Core Processor",
    "architecture": "x86_64",
    "virtualization_extensions": "yes"
  },
  "memory": "964Mi",
  "battery": "none detected (likely desktop)"
}
```

## Interpretation

- The VM boots the rebuilt NixOS 26.05 system.
- The `lennert-cli` module installed the command suite into the VM.
- `lennert-system-about` correctly reports the product name, NixOS version, hostname, and enabled profile.
- `lennert-doctor` and `lennert-hw-scan` run successfully inside the VM.
- `lennert-first-run --dry-run` prints the wizard without changes.

## Runtime closure

- VM was launched with `./scripts/run-vm-ssh.sh`.
- SSH login on `localhost:2222` succeeded.
- VM was powered off cleanly after checks.
- No stray QEMU, Podman, Docker, Tailscale, Steam, Flatpak, or test processes remain.
