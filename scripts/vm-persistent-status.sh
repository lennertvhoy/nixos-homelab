#!/usr/bin/env bash
set -euo pipefail

# vm-persistent-status.sh — show the status of the persistent libvirt test VM.

cd "$(dirname "$0")/.."
source scripts/vm-persistent-common.sh

usage() {
  cat <<'EOF'
Usage: scripts/vm-persistent-status.sh [OPTIONS]

Show the status of the persistent libvirt test VM.

Options:
  --help    Show this help message.
EOF
}

for arg in "$@"; do
  case "$arg" in
    --help|-h)
      usage
      exit 0
      ;;
    *)
      echo "Unknown option: $arg" >&2
      usage >&2
      exit 1
      ;;
  esac
done

echo "Persistent libvirt test VM"
echo "=========================="
echo "Name:         ${VM_NAME}"
echo "Disk:         ${DISK_PATH}"

if virsh --connect qemu:///session list --all | grep -qE "(^|\s)${VM_NAME}(\s|$)"; then
  STATE="$(virsh --connect qemu:///session domstate "$VM_NAME" 2>/dev/null || true)"
  echo "State:        ${STATE}"

  if [[ "$STATE" == "running" ]]; then
    SPICE_PORT="$(virsh --connect qemu:///session qemu-monitor-command "$VM_NAME" --cmd '{"execute":"query-spice"}' 2>/dev/null | grep -oE '"port":[0-9]+' | grep -oE '[0-9]+' || true)"
    if [[ -n "$SPICE_PORT" ]]; then
      echo "SPICE:        spice://127.0.0.1:${SPICE_PORT}"
    fi
    echo "SSH:          ssh -p ${SSH_PORT} ${SSH_USER}@localhost"
    echo "GUI:          virt-manager -> ${VM_NAME}"
  fi
else
  echo "State:        not defined"
  echo "Create it with: make vm-persistent-create"
fi

echo ""
echo "Management commands:"
echo "  make vm-persistent-create"
echo "  make vm-persistent-start"
echo "  make vm-persistent-stop"
echo "  make vm-persistent-rebuild"
echo "  make vm-persistent-delete"
echo "  make vm-persistent-status"
echo "  make vm-virt-manager      # open virt-manager on this VM"
