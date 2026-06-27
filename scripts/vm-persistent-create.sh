#!/usr/bin/env bash
set -euo pipefail

# vm-persistent-create.sh — create a persistent libvirt test VM for manual use.
#
# This VM is managed by libvirt/virt-manager and uses the same NixOS
# configuration as the ephemeral build-vm runner.  It is intended as a
# "daily test bench" for clicking around, testing onboarding, inspecting
# GNOME defaults, and running health checks repeatedly.
#
# The VM is reproducible: the kernel/initrd/cmdline come from the current
# flake build, and the persistent qcow2 disk is created with a known label
# and location.  Re-running this script is safe: it will not overwrite an
# existing disk or an existing libvirt domain.

cd "$(dirname "$0")/.."
source scripts/vm-persistent-common.sh

usage() {
  cat <<'EOF'
Usage: scripts/vm-persistent-create.sh [OPTIONS]

Create the persistent libvirt test VM.

Options:
  --force    If a domain with the same name exists, destroy and undefine it first.
  --help     Show this help message.

Prerequisites:
  - libvirtd is running and the user can connect to qemu:///session.
  - The flake has been built with `make build-vm` or this script will run it.

Examples:
  scripts/vm-persistent-create.sh
  scripts/vm-persistent-create.sh --force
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

if ! command -v virsh >/dev/null 2>&1; then
  echo "ERROR: virsh not found. Install libvirt client tools." >&2
  exit 1
fi

if ! virsh --connect qemu:///session list --all >/dev/null 2>&1; then
  echo "ERROR: cannot connect to qemu:///session. Is libvirtd running?" >&2
  exit 1
fi

# Build the ephemeral runner so kernel/initrd/cmdline are available.
if [[ ! -x "./result/bin/run-ff-nixos-replica-vm-vm" ]]; then
  echo "VM runner not found; building first with make build-vm..."
  make build-vm
fi

vm_persistent_ensure_dirs
vm_persistent_create_disk

if virsh --connect qemu:///session list --all | grep -qE "(^|\s)${VM_NAME}(\s|$)"; then
  if [[ "$force" == true ]]; then
    echo "Domain ${VM_NAME} exists; --force requested, removing it..."
    virsh --connect qemu:///session destroy "$VM_NAME" >/dev/null 2>&1 || true
    virsh --connect qemu:///session undefine "$VM_NAME" >/dev/null 2>&1 || true
  else
    echo "Domain ${VM_NAME} already exists. Use --force to recreate, or start it with:"
    echo "  make vm-persistent-start"
    exit 0
  fi
fi

KERNEL="$(vm_persistent_kernel)"
INITRD="$(vm_persistent_initrd)"
CMDLINE="$(vm_persistent_cmdline)"
SERIAL_LOG="$(vm_persistent_serial_log)"

# SELinux in enforcing mode prevents QEMU from accessing /nix/store.  The
# persistent VM is a local test bench, so we disable the MAC sandbox for it.
# This matches the ephemeral runner's behavior, which runs QEMU as the user.
echo "Creating persistent libvirt domain: ${VM_NAME}..."
virt-install \
  --name "$VM_NAME" \
  --memory 3072 \
  --vcpus 2 \
  --cpu host-model \
  --osinfo linux2024 \
  --disk path="$DISK_PATH",bus=virtio,cache=writeback \
  --filesystem /nix/store,nix-store,mode=squash \
  --filesystem "$(vm_persistent_shared_dir)",shared,mode=squash \
  --filesystem "$(vm_persistent_xchg_dir)",xchg,mode=squash \
  --boot kernel="$KERNEL",initrd="$INITRD",kernel_args="$CMDLINE" \
  --network none \
  --graphics spice,listen=127.0.0.1 \
  --channel unix,target_type=virtio,name=org.qemu.guest_agent.0 \
  --serial file,path="$SERIAL_LOG" \
  --qemu-commandline="-device virtio-net-pci,netdev=net0,id=net0,bus=pcie.0,addr=0x10 -netdev user,id=net0,hostfwd=tcp::${SSH_PORT}-:22" \
  --security type=none \
  --noautoconsole \
  --import

echo ""
echo "Persistent VM created."
echo "  Name:        ${VM_NAME}"
echo "  Disk:        ${DISK_PATH}"
echo "  Serial log:  ${SERIAL_LOG}"
echo "  SSH:         ssh -p ${SSH_PORT} ${SSH_USER}@localhost"
echo "  SPICE:       connect with virt-manager or remote-viewer spice://127.0.0.1:5900"
echo ""
echo "Start it with: make vm-persistent-start"
