#!/usr/bin/env bash
set -euo pipefail

cd "$(dirname "$0")/.."

RUNNER="./result/bin/run-ff-nixos-replica-vm-vm"

if [[ "${1:-}" == "--help" || "${1:-}" == "-h" ]]; then
    cat <<'EOF'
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
export QEMU_OPTS="${QEMU_OPTS:--nographic -m 2048}"

exec "$RUNNER" "$@"
