# Persistent Virt-Manager Test VM Proof

**Date:** 2026-06-27
**Slice:** Persistent libvirt/virt-manager test VM (precursor to BL-021)
**Host:** ff-nixos-replica-vm-persistent (libvirt domain)

## What was verified

A persistent libvirt domain `ff-nixos-replica-vm-persistent` was created from the repo scripts. It boots the current NixOS flake configuration, is visible in virt-manager, supports SPICE graphical display, and exposes SSH on localhost:2223.

## Commands used

```bash
./scripts/vm-persistent-create.sh --force
./scripts/vm-persistent-status.sh
ssh -p 2223 ff@localhost nixos-version
ssh -p 2223 ff@localhost lennert-first-run --dry-run
```

## Evidence files

- `persistent-vm-status.txt` — `vm-persistent-status` output
- `virsh-list-all.txt` — `virsh list --all` showing the domain
- `persistent-vm-nixos-version.txt` — `nixos-version` inside the VM
- `persistent-vm-first-run.txt` — `lennert-first-run --dry-run` inside the VM

## Safety properties verified

- The create script uses the existing `ff-nixos-replica-vm` identity with a `-persistent` suffix.
- The persistent qcow2 disk is at `~/.local/share/libvirt/images/ff-nixos-replica-vm-persistent.qcow2`.
- The delete script only targets the expected domain name and disk path and requires confirmation.
- The ephemeral automated VM boot test (`make test-vm-boot`) still uses port 2222 and remains unchanged.
- The persistent VM uses port 2223 to avoid conflicts with the ephemeral test.

## Result

The persistent libvirt test VM is operational and reproducibly created from repo scripts.
