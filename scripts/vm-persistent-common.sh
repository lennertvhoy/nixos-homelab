#!/usr/bin/env bash
# vm-persistent-common.sh — shared helpers for the persistent libvirt test VM.
# This file is meant to be sourced, not executed directly.

set -euo pipefail

REPO_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"

# Identity used for both the ephemeral automated test VM and the persistent
# libvirt test VM.  The persistent VM suffix is appended where a second name
# is required to avoid collisions.
VM_NAME="ff-nixos-replica-vm-persistent"
DISK_DIR="${HOME}/.local/share/libvirt/images"
DISK_PATH="${DISK_DIR}/${VM_NAME}.qcow2"
DISK_SIZE="8192M"
SSH_PORT="2223"
SSH_USER="ff"

# The build-vm runner provides kernel, initrd, and kernel command line.  We
# extract them so the persistent libvirt domain boots the same NixOS system.
vm_persistent_runner() {
  readlink -f "${REPO_ROOT}/result/bin/run-ff-nixos-replica-vm-vm"
}

vm_persistent_kernel() {
  local runner
  runner="$(vm_persistent_runner)"
  grep -oP -- '-kernel \$\{NIXPKGS_QEMU_KERNEL_[^}]+:-\K[^}]+' "$runner" | head -1
}

vm_persistent_initrd() {
  local runner
  runner="$(vm_persistent_runner)"
  grep -oP -- '-initrd \S+' "$runner" | head -1 | sed 's/-initrd //'
}

vm_persistent_cmdline() {
  local runner params_file params_template kernel_params
  runner="$(vm_persistent_runner)"
  params_template="$(grep -oP -- '-append "\K[^"]+' "$runner" | head -1)"
  params_file="$(echo "$params_template" | grep -oP -- 'cat /nix/store/[^/]+/kernel-params' | sed 's/cat //')"
  kernel_params="$(cat "$params_file")"
  echo "${kernel_params} $(echo "$params_template" | sed 's/\$(cat [^)]*)//' | sed 's/\$QEMU_KERNEL_PARAMS//')"
}

vm_persistent_serial_log() {
  echo "/tmp/${VM_NAME}-serial.log"
}

vm_persistent_shared_dir() {
  echo "/tmp/ff-nixos-replica-vm-shared"
}

vm_persistent_xchg_dir() {
  echo "/tmp/ff-nixos-replica-vm-xchg"
}

vm_persistent_ensure_dirs() {
  mkdir -p "$DISK_DIR" "$(vm_persistent_shared_dir)" "$(vm_persistent_xchg_dir)"
}

vm_persistent_create_disk() {
  if [[ -f "$DISK_PATH" ]]; then
    echo "Persistent disk already exists: $DISK_PATH"
    return 0
  fi
  echo "Creating persistent disk: $DISK_PATH (${DISK_SIZE})..."
  local temp_raw
  temp_raw="$(mktemp)"
  qemu-img create -f raw "$temp_raw" "$DISK_SIZE"
  mkfs.ext4 -L nixos "$temp_raw"
  qemu-img convert -f raw -O qcow2 "$temp_raw" "$DISK_PATH"
  rm -f "$temp_raw"
  echo "Disk created."
}

vm_persistent_wait_ssh() {
  local max_wait="${1:-60}"
  local elapsed=0
  echo "Waiting for SSH on localhost:${SSH_PORT} (up to ${max_wait}s)..."
  while [[ "$elapsed" -lt "$max_wait" ]]; do
    if nc -z localhost "$SSH_PORT" 2>/dev/null; then
      echo "SSH is available at localhost:${SSH_PORT}"
      return 0
    fi
    sleep 2
    elapsed=$((elapsed + 2))
  done
  echo "ERROR: SSH not available on localhost:${SSH_PORT} after ${max_wait}s" >&2
  return 1
}

vm_persistent_ssh() {
  ssh -o StrictHostKeyChecking=no -o UserKnownHostsFile=/dev/null -o ConnectTimeout=5 -p "$SSH_PORT" "${SSH_USER}@localhost" "$@"
}
