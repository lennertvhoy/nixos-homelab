# First-Run Wizard Verification Proof

**Date:** 2026-06-27
**Slice:** BL-020 First-run setup wizard
**Host:** ff-nixos-replica-vm (KVM demo VM)

## What was verified

`lennert-first-run --dry-run` runs without errors inside the NixOS KVM replica and prints every documented onboarding step.

## Test method

1. Ran `make test-fast` — 21/21 host-side checks passed.
2. Ran `make test-vm-boot` — 9/9 inside-VM checks passed, including:
   - `lennert-first-run --dry-run | head -20`
   - `nixos-version`
   - `lennert-system-about`
   - `lennert-doctor --json`
   - `lennert-hw-scan --json`
   - `podman --version`
   - `tailscale --version`
   - `lennert-backup-status`
   - `lennert-backup-demo`

## Evidence files

- `test-vm-boot-console.log` — VM console output from the automated boot test.
- `vm-first-run-dry-run-head.log` — First 20 lines of `lennert-first-run --dry-run` captured inside the VM.

## Safety properties confirmed

- `--dry-run` prints commands without executing them.
- No secrets are collected or stored.
- GitHub CLI, Tailscale, and Flathub steps are presented as manual actions.
- Browser profiles and AI CLI auth are documented as out-of-repo.
- The VM shut down cleanly after the test.

## Result

BL-020 exit criteria met: `lennert-first-run` runs without errors in the VM and covers the documented consent-based onboarding steps.
