#!/usr/bin/env bash
set -euo pipefail

# vm-virt-manager-show.sh — open virt-manager focused on the persistent NixOS VM.
#
# The persistent libvirt test VM is defined on qemu:///session (unprivileged).
# virt-manager defaults to qemu:///system, so this script ensures the user
# session connection is configured and then opens the VM console directly.

VM_NAME="ff-nixos-replica-vm-persistent"

# Ensure virt-manager auto-connects to the user session as well as the system.
ensure_session_connection() {
  local current_uris current_autoconnect
  current_uris="$(gsettings get org.virt-manager.virt-manager.connections uris 2>/dev/null || true)"
  current_autoconnect="$(gsettings get org.virt-manager.virt-manager.connections autoconnect 2>/dev/null || true)"

  if [[ "$current_uris" != *"qemu:///session"* ]]; then
    gsettings set org.virt-manager.virt-manager.connections uris "['qemu:///system', 'qemu:///session']"
  fi
  if [[ "$current_autoconnect" != *"qemu:///session"* ]]; then
    gsettings set org.virt-manager.virt-manager.connections autoconnect "['qemu:///system', 'qemu:///session']"
  fi
}

if ! command -v virt-manager >/dev/null 2>&1; then
  echo "ERROR: virt-manager is not installed or not in PATH." >&2
  exit 1
fi

ensure_session_connection

if virsh -c qemu:///session list --all | grep -qE "(^|\s)${VM_NAME}(\s|$)"; then
  echo "Opening virt-manager console for ${VM_NAME} on QEMU/KVM User session..."
  exec virt-manager --connect qemu:///session --show-domain-console "$VM_NAME"
else
  echo "WARNING: ${VM_NAME} is not defined on qemu:///session." >&2
  echo "Create it first with: make vm-persistent-create" >&2
  echo "Opening virt-manager anyway..."
  exec virt-manager --connect qemu:///session
fi
