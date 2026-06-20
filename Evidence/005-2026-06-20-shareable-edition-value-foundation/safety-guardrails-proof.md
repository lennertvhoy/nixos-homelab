# Safety Guardrails Proof

**Date:** 2026-06-20
**Slice:** BL-015 Shareable NixOS Edition Value Foundation

## Guarded targets

The following Makefile targets are guarded and refuse by default:

- `make switch`
- `make install-baremetal`
- `make format-disk`

## Proof: refusal without approval file

```bash
$ make switch

ERROR: This target is guarded and refused by default.

Reason: activating this NixOS configuration on bare metal or formatting disks
can destroy data. This repository is designed to be safe to clone and build
in a KVM VM without risking the host.

To proceed past this guard, create a human approval file:

  touch .human-approved-baremetal

Then re-run the target. The target will still only print the next manual steps
and will NOT perform any destructive action automatically.

make: *** [Makefile:85: guard-check] Error 1
```

`make install-baremetal` and `make format-disk` produce equivalent refusal messages.

## Proof: approval file only enables next-step messages

```bash
$ touch .human-approved-baremetal
$ make switch

Guard passed: .human-approved-baremetal exists.

This target does NOT run 'nixos-rebuild switch' for you.
If you are inside the VM and want to switch the VM, run manually:

  sudo nixos-rebuild switch --flake .#ff-nixos-replica-vm

If you are on bare metal, stop and confirm you have:
  1. A backup target and restore plan.
  2. NixOS installation media ready.
  3. Explicit human approval from Lennert.
```

No `nixos-rebuild switch` was executed. The target only prints instructions.

## Files

- `Makefile`
- `.gitignore` (ignores `.human-approved-baremetal` so it is never committed)
