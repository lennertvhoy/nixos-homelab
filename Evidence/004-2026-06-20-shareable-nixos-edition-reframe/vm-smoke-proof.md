# VM Smoke Proof: Shareable NixOS Edition Reframe

**Date:** 2026-06-20
**VM launch mode:** `./scripts/run-vm-nested.sh` (`-cpu host` nested-virt passthrough)
**SSH endpoint:** `localhost:2222`
**User:** `ff`

## Commands run inside the VM

```bash
nixos-version
podman --version
tailscale --version
```

## Output

```
26.05.20260611.a037402 (Yarara)
podman version 5.8.2
1.98.2
  long version: 1.98.2
  go version: go1.26.3
```

## Interpretation

- `nixos-version` confirms the VM is running NixOS 26.05 (Yarara) from the flake.
- `podman --version` confirms rootless containers are available (BL-007 preserved).
- `tailscale --version` confirms the Tailscale CLI is present (BL-008 daemon package preserved).

## Runtime identity

- Host process: `qemu-system-x86_64` launched by `./scripts/run-vm-nested.sh`
- VM hostname: `ff-nixos-replica-vm`
- Rebuilt in this slice: yes
- Evidence captured after SSH login succeeded on `localhost:2222`
