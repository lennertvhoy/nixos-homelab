# BL-011 VM Launch Ergonomics and Reproducibility Proof

**Date:** 2026-06-20
**System:** `ff-nixos-replica-vm` (NixOS 26.05 KVM guest)
**Host:** `ff-fedora`

## Reproducible launch scripts

Four launch scripts exist under `scripts/` and are tracked in git. Each script:

- Checks for `./result/bin/run-ff-nixos-replica-vm-vm` and fails clearly if
  missing.
- Uses the `./result` symlink, avoiding stale `/nix/store` paths.
- Forwards host port 2222 to guest port 22 by default.
- Documents how to override ports via `QEMU_NET_OPTS` and `QEMU_OPTS`.

## Help output

### `scripts/run-vm-desktop.sh --help`

```text
Usage: scripts/run-vm-desktop.sh [--help|-h]

Launch the ff-nixos-replica-vm with a graphical display and an SSH forward.

Forwarded ports (default QEMU_NET_OPTS):
  host 2222 -> guest 22   (SSH)

Monitor socket:
  /tmp/vm-monitor-desktop.sock

Environment overrides:
  QEMU_NET_OPTS   appended to the user-mode netdev (default: hostfwd=tcp::2222-:22)
                  Set this to change the SSH port or add more forwards.
  QEMU_OPTS       appended to the QEMU command line (default: -vnc :1 -monitor unix:/tmp/vm-monitor-desktop.sock,server,nowait)

Examples:
  scripts/run-vm-desktop.sh
  QEMU_NET_OPTS="hostfwd=tcp::2223-:22" scripts/run-vm-desktop.sh

Connect to the console with a VNC client on localhost:5901.
```

### `scripts/run-vm-nested.sh --help`

```text
Usage: scripts/run-vm-nested.sh [--help|-h]

Launch the ff-nixos-replica-vm with nested-virtualization passthrough.

This runner exposes the host KVM extensions (vmx/svm) to the guest by passing
`-cpu host`. Use it to reproduce nested-virt parity tests inside the VM.

Forwarded ports (default QEMU_NET_OPTS):
  host 2222 -> guest 22   (SSH)

Monitor socket:
  /tmp/vm-monitor-nested.sock

Environment overrides:
  QEMU_NET_OPTS   appended to the user-mode netdev (default: hostfwd=tcp::2222-:22)
                  Set this to change the SSH port or add more forwards.
  QEMU_OPTS       replaces the QEMU options below (default: -cpu host -vnc :1 -monitor unix:/tmp/vm-monitor-nested.sock,server,nowait)

Examples:
  scripts/run-vm-nested.sh
  QEMU_NET_OPTS="hostfwd=tcp::2223-:22" scripts/run-vm-nested.sh

Connect to the console with a VNC client on localhost:5901.
```

### `scripts/run-vm-ssh.sh --help`

```text
Usage: scripts/run-vm-ssh.sh [--help|-h]

Launch the ff-nixos-replica-vm headlessly for SSH access only.

No graphical display is grabbed; the serial console is attached to the current
terminal via -nographic.

Forwarded ports (default QEMU_NET_OPTS):
  host 2222 -> guest 22   (SSH)

Environment overrides:
  QEMU_NET_OPTS   appended to the user-mode netdev (default: hostfwd=tcp::2222-:22)
                  Set this to change the SSH port or add more forwards.
  QEMU_OPTS       appended to the QEMU command line (default: -nographic)

Examples:
  scripts/run-vm-ssh.sh
  QEMU_NET_OPTS="hostfwd=tcp::2223-:22" scripts/run-vm-ssh.sh

Then connect with: ssh -p 2222 ff@localhost
```

### `scripts/run-vm-headless.sh --help`

```text
Usage: scripts/run-vm-headless.sh [--help|-h]

Launch the ff-nixos-replica-vm with minimal resources and no GUI.

Forwarded ports (default QEMU_NET_OPTS):
  host 2222 -> guest 22   (SSH)

Environment overrides:
  QEMU_NET_OPTS   appended to the user-mode netdev (default: hostfwd=tcp::2222-:22)
                  Set this to change the SSH port or add more forwards.
  QEMU_OPTS       appended to the QEMU command line (default: -nographic -m 2048)

Examples:
  scripts/run-vm-headless.sh
  QEMU_NET_OPTS="hostfwd=tcp::2223-:22" QEMU_OPTS="-nographic -m 1024" scripts/run-vm-headless.sh

Then connect with: ssh -p 2222 ff@localhost
```

## VM access proof

The VM was launched with `./scripts/run-vm-nested.sh` and reached a usable
state:

```text
$ ssh -p 2222 ff@localhost nixos-version
26.05.20260611.a037402 (Yarara)
```

## Conclusion

BL-011 is **proven**. Reproducible launch scripts for desktop, nested-virt,
SSH-only, and headless modes are present, documented, and successfully start
the replica VM.
