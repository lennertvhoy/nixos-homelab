#!/usr/bin/env bash
set -euo pipefail

cd "$(dirname "$0")/.."

RUNNER="./result/bin/run-ff-nixos-replica-vm-vm"

if [[ "${1:-}" == "--help" || "${1:-}" == "-h" ]]; then
    cat <<'EOF'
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
EOF
    exit 0
fi

if [[ ! -x "$RUNNER" ]]; then
    cat <<'EOF' >&2
Error: VM runner not found at ./result/bin/run-ff-nixos-replica-vm-vm
Build it first with:
  nixos-rebuild build-vm --flake .#ff-nixos-replica-vm
EOF
    exit 1
fi

export QEMU_NET_OPTS="${QEMU_NET_OPTS:-hostfwd=tcp::2222-:22}"
export QEMU_OPTS="${QEMU_OPTS:--vnc :1 -monitor unix:/tmp/vm-monitor-desktop.sock,server,nowait}"

exec "$RUNNER" "$@"
