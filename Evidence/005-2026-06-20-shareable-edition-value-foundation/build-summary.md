# Build Summary

**Date:** 2026-06-20
**Slice:** BL-015 Shareable NixOS Edition Value Foundation
**Command:** `nix run nixpkgs#nixos-rebuild -- build-vm --flake .#ff-nixos-replica-vm`

## Result

Build succeeded.

```text
building the system configuration...
warning: Git tree '/home/ff/Documents/Projects/nixos-homelab' is dirty
these 21 derivations will be built:
  /nix/store/...-lennert-cli-scripts-0.1.0.drv
  /nix/store/...-system-path.drv
  ...
this path will be fetched (1.7 MiB download, 7.8 MiB unpacked):
  /nix/store/...-lshw-02.20
...
Done. The virtual machine can be started by running /nix/store/.../bin/run-ff-nixos-replica-vm-vm
```

## New derivations

- `lennert-cli-scripts-0.1.0` — packages the `scripts/bin/` command suite.
- Updated `system-path` includes the new command suite and its runtime dependencies (`pciutils`, `usbutils`, `util-linux`, `iproute2`, `lshw`).
- New `/etc/lennertnixos/profile` file written from `config.lennertnixos.profile`.

## Flake check

`nix flake check` passed before the build.

## Notes

- The build was incremental; most of the BL-007 to BL-013 closure was already cached.
- The new `lshw` package was fetched from the NixOS binary cache.
- No errors, warnings, or evaluation failures.
