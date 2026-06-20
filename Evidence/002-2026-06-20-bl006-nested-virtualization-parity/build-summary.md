# Build Summary (BL-006)

**Date:** 2026-06-20  
**Host:** `ff-fedora`  
**Flake output:** `.#ff-nixos-replica-vm`

## Commands Run

```bash
python3 scripts/check_state_docs.py --bootstrap-gate
nix flake check
nix run nixpkgs#nixos-rebuild -- build-vm --flake .#ff-nixos-replica-vm
```

All three commands succeeded.

## flake check

```text
evaluating flake...
checking flake output 'nixosConfigurations'...
checking NixOS configuration 'nixosConfigurations.ff-nixos-replica-vm'...
checking NixOS configuration 'nixosConfigurations.ff-baremetal'...
all checks passed!
```

## build-vm

```text
building the system configuration...
these 31 derivations will be built:
  ...
these 6 paths will be fetched (139.3 MiB download, 991.9 MiB unpacked):
  ...
Done. The virtual machine can be started by running /nix/store/bl95mw84yl4b34gvm7fjc06mlzv9cj34-nixos-vm/bin/run-ff-nixos-replica-vm-vm
```

## Notable Changes in This Build

- `modules/virtualization/kvm.nix` expanded: libvirtd + qemu_kvm + swtpm,
  `programs.virt-manager.enable`, `spiceUSBRedirection`, guest agents,
  `qemu` and `virt-viewer` packages.
- `hosts/ff-nixos-replica-vm/default.nix`: added user `ff` to the `kvm` group.
- OVMF is provided by QEMU in this nixpkgs revision; the obsolete
  `virtualisation.libvirtd.qemu.ovmf.enable` option was removed.

## VM Launch for This Session

```bash
cd /home/ff/Documents/Projects/nixos-homelab
QEMU_OPTS="-cpu host -vnc :1 -monitor unix:/tmp/vm-monitor-bl006.sock,server,nowait" \
QEMU_NET_OPTS="hostfwd=tcp::2222-:22" \
./result/bin/run-ff-nixos-replica-vm-vm
```

`-cpu host` is required to expose the host's `svm`/`vmx` extensions to the guest
so that nested `/dev/kvm` is created inside the replica.
