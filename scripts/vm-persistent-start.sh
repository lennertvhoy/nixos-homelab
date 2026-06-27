#!/usr/bin/env bash
set -euo pipefail

# vm-persistent-start.sh — start the persistent libvirt test VM.

cd "$(dirname "$0")/.."
source scripts/vm-persistent-common.sh

usage() {
  cat <<'EOF'
Usage: scripts/vm-persistent-start.sh [OPTIONS]

Start the persistent libvirt test VM and wait for SSH to become available.

Options:
  --wait-ssh SECONDS   Max seconds to wait for SSH (default: 120).
  --no-wait            Start the VM but do not wait for SSH.
  --help               Show this help message.
EOF
}

wait_ssh=true
max_wait=240
for arg in "$@"; do
  case "$arg" in
    --help|-h)
      usage
      exit 0
      ;;
    --wait-ssh)
      echo "ERROR: --wait-ssh requires a value" >&2
      exit 1
      ;;
    --wait-ssh=*)
      max_wait="${arg#*=}"
      ;;
    --no-wait)
      wait_ssh=false
      ;;
    *)
      echo "Unknown option: $arg" >&2
      usage >&2
      exit 1
      ;;
  esac
done

if ! virsh --connect qemu:///session list --all | grep -qE "(^|\s)${VM_NAME}(\s|$)"; then
  echo "ERROR: Domain ${VM_NAME} does not exist. Create it first with:"
  echo "  make vm-persistent-create"
  exit 1
fi

STATE="$(virsh --connect qemu:///session domstate "$VM_NAME" 2>/dev/null || true)"
if [[ "$STATE" == "running" ]]; then
  echo "Domain ${VM_NAME} is already running."
else
  echo "Starting domain ${VM_NAME}..."
  virsh --connect qemu:///session start "$VM_NAME"
fi

if [[ "$wait_ssh" == true ]]; then
  vm_persistent_wait_ssh "$max_wait"
  echo ""
  echo "Access the VM:"
  echo "  SSH:    ssh -p ${SSH_PORT} ${SSH_USER}@localhost"
  echo "  GUI:    virt-manager -> ${VM_NAME}"
fi
