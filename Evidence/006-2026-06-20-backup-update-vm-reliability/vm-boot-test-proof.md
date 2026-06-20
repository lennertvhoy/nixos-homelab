# Automated VM Boot Test Proof (BL-018)

**Date:** 2026-06-20
**Script:** `scripts/test-vm-boot.sh`
**Status:** VM boots, SSH ready in ~4s, all inside-VM checks pass, clean shutdown

## Test commands

```bash
$ make test-vm-boot
./scripts/test-vm-boot.sh
Automated VM boot test
======================
Runner:    ./result/bin/run-ff-nixos-replica-vm-vm
SSH:       ff@localhost:2222
Max wait:  180s
Console:   /tmp/lennert-test-vm-boot-console.log

Starting VM...
Checking host port forwarding...
Host port 2222 is listening.
Waiting for SSH on localhost:2222 (up to 180s)...
SSH ready after 4s

Running inside VM: nixos-version
  PASS: nixos-version
Running inside VM: lennert-system-about
  PASS: lennert-system-about
Running inside VM: lennert-doctor --json
  PASS: lennert-doctor --json
Running inside VM: lennert-hw-scan --json
  PASS: lennert-hw-scan --json
Running inside VM: lennert-first-run --dry-run
  PASS: lennert-first-run --dry-run
Running inside VM: podman --version
  PASS: podman --version
Running inside VM: tailscale --version
  PASS: tailscale --version
Running inside VM: lennert-backup-status
  PASS: lennert-backup-status
Running inside VM: lennert-backup-demo
  PASS: lennert-backup-demo

Proof snippet — nixos-version:
26.05.20260611.a037402 (Yarara)

==============================
Passed: 9
Failed: 0
Shutting down VM...
VM shut down cleanly.
```

```bash
$ make test-all
./scripts/test-vm-smoke.sh      # 21/21 host-side checks passed
./scripts/test-vm-boot.sh       # 9/9 inside-VM checks passed
```

## Design

- Requires `./result/bin/run-ff-nixos-replica-vm-vm` (build first with `make build-vm`).
- Configurable SSH port via `VM_BOOT_SSH_PORT` (default 2222).
- Bounded wait for SSH readiness via `VM_BOOT_MAX_WAIT` (default 180s).
- Uses QEMU monitor socket for graceful `system_powerdown`.
- Cleanup trap removes pidfile, monitor socket, and console log.
- Uses `sshpass` with the VM's initial password for automated SSH login.

## What is proven

- The rebuilt VM boots reliably.
- SSH is reachable within seconds.
- Inside-VM command suite works: `nixos-version`, `lennert-system-about`, `lennert-doctor`, `lennert-hw-scan`, `lennert-first-run`, `podman`, `tailscale`.
- Backup commands work inside the VM.
- VM shuts down cleanly and leaves no stray QEMU process.

## Evidence files

- `Evidence/006-2026-06-20-backup-update-vm-reliability/vm-nixos-version.txt`
- `Evidence/006-2026-06-20-backup-update-vm-reliability/vm-system-about.txt`
- `Evidence/006-2026-06-20-backup-update-vm-reliability/vm-doctor.json`
- `Evidence/006-2026-06-20-backup-update-vm-reliability/vm-hw-scan.json`
- `Evidence/006-2026-06-20-backup-update-vm-reliability/vm-first-run.txt`
- `Evidence/006-2026-06-20-backup-update-vm-reliability/vm-backup-status.json`
- `Evidence/006-2026-06-20-backup-update-vm-reliability/vm-backup-demo.json`
- `Evidence/006-2026-06-20-backup-update-vm-reliability/vm-podman.txt`
- `Evidence/006-2026-06-20-backup-update-vm-reliability/vm-tailscale.txt`
