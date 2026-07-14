# Testing the NixOS Edition

This document describes how to verify the NixOS Edition locally. The goal is a fast, bounded, and reliable set of checks that can run on the host and inside the VM.

## Host-side checks

### StateSpec hygiene

```bash
make check
```

Runs `scripts/check_state_docs.py --bootstrap-gate`.

### Flake evaluation

```bash
nix flake check
```

Should report `warning: unknown flake output` only for expected outputs, and `all checks passed!`.

### VM build

```bash
make build-vm
```

Builds the KVM demo VM. Produces a `./result` symlink with the runner script.

### Dangerous target guardrails

These targets must refuse by default and must not perform any destructive action:

```bash
make switch
make install-baremetal
make format-disk
```

Each should print an error asking for `.human-approved-baremetal`.

### Command suite (host)

```bash
lennert-system-about --help
lennert-system-about
lennert-doctor --help
lennert-doctor --json
lennert-hw-scan --help
lennert-hw-scan --json
lennert-first-run --dry-run
```

These should run without errors and produce useful output even on non-NixOS hosts.

### VM smoke test foundation

```bash
make test-vm-smoke
# alias:
make test-fast
```

Validates launch scripts, Makefile guardrails, and host-side command availability. Does not boot the VM.

### Automated VM boot test

```bash
make build-vm
make test-vm-boot
```

Boots the built VM, waits for SSH on a configurable port, runs inside-VM checks, and shuts the VM down cleanly.

Environment overrides:

| Variable | Default | Purpose |
|---|---|---|
| `VM_BOOT_SSH_PORT` | `2222` | Host port forwarded to guest SSH |
| `VM_BOOT_MAX_WAIT` | `180` | Seconds to wait for SSH readiness |
| `VM_BOOT_LOG_DIR` | `/tmp` | Directory for console and monitor logs |

Example with a non-default port:

```bash
VM_BOOT_SSH_PORT=2223 make test-vm-boot
```

### Run all tests

```bash
make test-all
```

Runs `make test-fast` followed by `make test-vm-boot`.

## Inside-VM checks

After booting the VM:

```bash
ssh -p 2222 ff@localhost
```

Then run:

```bash
nixos-version
lennert-system-about
lennert-doctor
lennert-hw-scan --json
lennert-first-run --dry-run
podman --version
docker --version  # alias to podman
tailscale --version
flatpak --version
```

## Manual full VM boot test

```bash
make build-vm
make run-vm-ssh
# wait for SSH
ssh -p 2222 ff@localhost lennert-doctor
ssh -p 2222 ff@localhost poweroff
```

This proves the built VM boots and the command suite is available inside.

## Automated test suite future work

- Check that dangerous Makefile targets refuse even with `.human-approved-baremetal`.
- Validate docs links and state file structure.
- Add CI (GitHub Actions) to run `nix flake check` on every push.

## Current status

- `make check`, `nix flake check`, `make build-vm`, and `make test-vm-smoke` are the host-side foundation.
- `make test-vm-boot` automatically boots the VM, runs SSH checks, and shuts it down.
- `make test-all` runs both host-side and VM boot tests.
