#!/usr/bin/env bash
set -euo pipefail

# vm-persistent-stop.sh — stop the persistent libvirt test VM gracefully.

cd "$(dirname "$0")/.."
source scripts/vm-persistent-common.sh

usage() {
  cat <<'EOF'
Usage: scripts/vm-persistent-stop.sh [OPTIONS]

Stop the persistent libvirt test VM.  The default is a graceful ACPI shutdown.
Use --force only when the VM is hung.

Options:
  --force    Destroy the VM immediately (unclean shutdown).
  --help     Show this help message.
EOF
}

force=false
for arg in "$@"; do
  case "$arg" in
    --help|-h)
      usage
      exit 0
      ;;
    --force)
      force=true
      ;;
    *)
      echo "Unknown option: $arg" >&2
      usage >&2
      exit 1
      ;;
  esac
done

if ! virsh --connect qemu:///session list --all | grep -qE "(^|\s)${VM_NAME}(\s|$)"; then
  echo "Domain ${VM_NAME} does not exist."
  exit 0
fi

STATE="$(virsh --connect qemu:///session domstate "$VM_NAME" 2>/dev/null || true)"
if [[ "$STATE" != "running" ]]; then
  echo "Domain ${VM_NAME} is not running (state: ${STATE})."
  exit 0
fi

if [[ "$force" == true ]]; then
  echo "Forcefully destroying ${VM_NAME}..."
  virsh --connect qemu:///session destroy "$VM_NAME"
else
  echo "Gracefully shutting down ${VM_NAME}..."
  virsh --connect qemu:///session shutdown "$VM_NAME"
  echo "Shutdown requested. The VM may take a few seconds to power off."
fi
