# Build Summary: BL-016/017/018 Reliability Sprint

**Date:** 2026-06-20
**Host:** ff-fedora (Fedora Linux 44)
**Nix version:** 2.34.7

## Build commands

```bash
$ source /home/ff/.nix-profile/etc/profile.d/nix.sh
$ nix flake check
warning: Git tree '/home/ff/Documents/Projects/nixos-homelab' is dirty
evaluating flake...
checking flake output 'nixosConfigurations'...
checking NixOS configuration 'nixosConfigurations.ff-nixos-replica-vm'...
checking NixOS configuration 'nixosConfigurations.ff-baremetal'...
all checks passed!

$ nix run nixpkgs#nixos-rebuild -- build-vm --flake .#ff-nixos-replica-vm
building the system configuration...
warning: Git tree '/home/ff/Documents/Projects/nixos-homelab' is dirty
...
Done. The virtual machine can be started by running /nix/store/83wn91g5hvbnwc3ycnw9sfhd7i8gj5zc-nixos-vm/bin/run-ff-nixos-replica-vm-vm
```

## What changed in the build

- Added `modules/backup/default.nix` installing restic.
- Imported `modules/backup` in `hosts/ff-nixos-replica-vm/default.nix`.
- Updated `scripts/bin/lennert-doctor` with backup/update/test checks.
- Updated `scripts/bin/lennert-system-about` and `scripts/bin/lennert-first-run`.
- Added `scripts/bin/lennert-backup-status` and `scripts/bin/lennert-backup-demo`.
- Added `scripts/test-vm-boot.sh`.

## Result

- `nix flake check` passed.
- `nixos-rebuild build-vm` succeeded.
- `./result` symlink points to the new VM runner.
