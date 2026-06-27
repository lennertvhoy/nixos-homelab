#!/usr/bin/env bash
set -euo pipefail

# vm-persistent-rebuild.sh — rebuild the persistent VM from the current flake.
#
# The persistent qcow2 disk is preserved across rebuilds so manual state
# (installed packages with nix-env, /etc, /var, user home) survives.  Only
# the libvirt domain is redefined with the new kernel/initrd/cmdline.

cd "$(dirname "$0")/.."
source scripts/vm-persistent-common.sh

usage() {
  cat <<'EOF'
Usage: scripts/vm-persistent-rebuild.sh [OPTIONS]

Rebuild the persistent libvirt test VM from the current flake.

Options:
  --stop-first    Stop the VM before rebuilding (default: yes).
  --help          Show this help message.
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

echo "Building current flake..."
make build-vm

if virsh --connect qemu:///session list --all | grep -qE "(^|\s)${VM_NAME}(\s|$)"; then
  STATE="$(virsh --connect qemu:///session domstate "$VM_NAME" 2>/dev/null || true)"
  if [[ "$STATE" == "running" ]]; then
    echo "Stopping ${VM_NAME}..."
    virsh --connect qemu:///session shutdown "$VM_NAME" >/dev/null 2>&1 || true
    # Wait up to 30 seconds for clean shutdown.
    for _ in $(seq 1 15); do
      STATE="$(virsh --connect qemu:///session domstate "$VM_NAME" 2>/dev/null || true)"
      [[ "$STATE" != "running" ]] && break
      sleep 2
    done
    if [[ "$STATE" == "running" ]]; then
      echo "VM did not shut down cleanly; destroying it."
      virsh --connect qemu:///session destroy "$VM_NAME" >/dev/null 2>&1 || true
    fi
  fi
  echo "Undefining old ${VM_NAME} domain..."
  virsh --connect qemu:///session undefine "$VM_NAME" >/dev/null 2>&1 || true
fi

echo "Recreating persistent domain with new kernel/initrd/cmdline..."
exec scripts/vm-persistent-create.sh
