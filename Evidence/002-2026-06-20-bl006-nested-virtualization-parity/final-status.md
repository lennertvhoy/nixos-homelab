# BL-006 Session Final Status

**Date:** 2026-06-20  
**Branch:** `main`  
**Head:** `7e395917feef50410b873e314eaa2779535dd407` (will advance after commit)  
**Scope:** Virtualization / nested virtualization parity for the NixOS KVM replica.

## Closure Status

**completed** — nested virtualization parity is proven inside the replica VM.

## What Was Added

- `modules/virtualization/kvm.nix`: libvirtd + qemu_kvm + swtpm,
  `programs.virt-manager.enable`, `spiceUSBRedirection`, guest agents,
  `qemu` and `virt-viewer` system packages.
- `hosts/ff-nixos-replica-vm/default.nix`: added user `ff` to the `kvm` group.

## What Was Not Added

- No bare-metal activation or `ff-baremetal` changes.
- No `nixos-anywhere` usage.
- No Tailscale/remote-access parity (BL-008).
- No gaming parity (BL-009).
- No secrets or host credentials copied.

## Verification Summary

- `python3 scripts/check_state_docs.py --bootstrap-gate` ✅
- `nix flake check` ✅
- `nixos-rebuild build-vm --flake .#ff-nixos-replica-vm` ✅
- VM booted to GDM with user `ff` ✅
- Inside VM: `/dev/kvm` present, `kvm_amd` loaded, `nested=1` ✅
- `libvirtd` active, `virsh` 12.2.0, `qemu-system-x86_64` 10.2.2 ✅
- `virt-host-validate` QEMU hardware virtualization PASS ✅
- Real nested Alpine Linux VM booted with `-enable-kvm` inside the replica ✅

## Runtime Status

The replica VM was running during evidence capture (VNC :1, SSH localhost:2222,
monitor `/tmp/vm-monitor-bl006.sock`) and was stopped after verification by the
background task timeout. All evidence was already saved before shutdown, so no
further runtime is required.

To reproduce the running state:
```bash
cd /home/ff/Documents/Projects/nixos-homelab
QEMU_OPTS="-cpu host -vnc :1 -monitor unix:/tmp/vm-monitor-bl006.sock,server,nowait" \
QEMU_NET_OPTS="hostfwd=tcp::2222-:22" \
./result/bin/run-ff-nixos-replica-vm-vm
```

## Evidence Files

1. `host-preflight.md`
2. `build-summary.md`
3. `build-log.txt`
4. `vm-login.png`
5. `nested-virt-proof.md`
6. `final-status.md`

## Next Recommended Action

- Execute **BL-007** (containers / Podman / Docker parity) inside the same KVM
  replica.
