#!/usr/bin/env bash
set -euo pipefail

# vm-persistent-delete.sh — delete the persistent libvirt test VM.
#
# Safety: this script only operates on the domain named
# ff-nixos-replica-vm-persistent and the disk at the known path
# ~/.local/share/libvirt/images/ff-nixos-replica-vm-persistent.qcow2.
# It refuses to delete unrelated libvirt domains or disks.

cd "$(dirname "$0")/.."
source scripts/vm-persistent-common.sh

usage() {
  cat <<'EOF'
Usage: scripts/vm-persistent-delete.sh [OPTIONS]

Delete the persistent libvirt test VM and optionally its disk.

Options:
  --yes      Skip the interactive confirmation.
  --keep-disk    Delete the domain but keep the persistent disk.
  --help     Show this help message.
EOF
}

yes=false
keep_disk=false
for arg in "$@"; do
  case "$arg" in
    --help|-h)
      usage
      exit 0
      ;;
    --yes)
      yes=true
      ;;
    --keep-disk)
      keep_disk=true
      ;;
    *)
      echo "Unknown option: $arg" >&2
      usage >&2
      exit 1
      ;;
  esac
done

# Double-check we are targeting exactly the expected domain.
if [[ "$VM_NAME" != "ff-nixos-replica-vm-persistent" ]]; then
  echo "ERROR: unexpected VM_NAME value: ${VM_NAME}" >&2
  exit 1
fi

# Only proceed if the domain exists and has the expected name.
if ! virsh --connect qemu:///session list --all | grep -qE "(^|\s)${VM_NAME}(\s|$)"; then
  echo "Domain ${VM_NAME} does not exist."
else
  echo "Domain to delete: ${VM_NAME}"
fi

echo "Disk to delete:   ${DISK_PATH}"
if [[ "$keep_disk" == true ]]; then
  echo "Disk retention:   --keep-disk requested; disk will NOT be deleted."
fi

if [[ "$yes" != true ]]; then
  echo ""
  read -rp "Are you sure you want to delete the domain and disk? Type 'yes' to proceed: " answer
  if [[ "$answer" != "yes" ]]; then
    echo "Aborted."
    exit 0
  fi
fi

if virsh --connect qemu:///session list --all | grep -qE "(^|\s)${VM_NAME}(\s|$)"; then
  STATE="$(virsh --connect qemu:///session domstate "$VM_NAME" 2>/dev/null || true)"
  if [[ "$STATE" == "running" ]]; then
    echo "Destroying running domain ${VM_NAME}..."
    virsh --connect qemu:///session destroy "$VM_NAME"
  fi
  echo "Undefining domain ${VM_NAME}..."
  virsh --connect qemu:///session undefine "$VM_NAME"
fi

if [[ "$keep_disk" != true ]]; then
  if [[ -f "$DISK_PATH" ]]; then
    # Verify the path is still the expected one before deleting.
    if [[ "$DISK_PATH" == "${HOME}/.local/share/libvirt/images/ff-nixos-replica-vm-persistent.qcow2" ]]; then
      echo "Deleting disk ${DISK_PATH}..."
      rm -f "$DISK_PATH"
    else
      echo "ERROR: disk path mismatch; refusing to delete ${DISK_PATH}" >&2
      exit 1
    fi
  else
    echo "Disk ${DISK_PATH} not found; nothing to delete."
  fi
fi

echo "Persistent VM deleted."
