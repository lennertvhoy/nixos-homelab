# BL-021 Doctor / Health-Check Command Proof

**Date:** 2026-06-27
**Slice:** BL-021 Doctor / health-check command
**Hosts:** ff-fedora (host), ff-nixos-replica-vm-persistent (libvirt VM)

## What was verified

`lennert-doctor` and `lennert-doctor --json` run without errors and classify every documented health area as OK / WARN / MANUAL / BLOCKED / SKIP.

## Checks verified

### Inside the persistent NixOS VM

- `vm_mode` correctly reports `persistent-libvirt`
- `host identity` confirms hostname `ff-nixos-replica-vm`
- `NixOS generation` reports `26.05.20260611.a037402 (Yarara)`
- `clock/time sync` reports WARN: timezone correct, no active NTP daemon (time set from host RTC)
- `required commands` confirms git, gh, podman, flatpak, tailscale, ssh, sshd available
- `container stack` reports Podman rootless ready
- `VM/KVM readiness` reports `/dev/kvm missing inside VM` (expected without nested virt)
- `Tailscale` reports installed and authenticated
- `GitHub auth`, `Flatpak/Flathub`, `first-run onboarding` correctly report MANUAL items
- `backup status` reports WARN (no real target configured)
- `safety guardrails` reports BLOCKED (no approval file)
- `StateDD consistency` reports SKIP inside the VM (repo not present)

### On the Fedora host

- `vm_mode` reports `bare-metal` (Fedora host)
- `flake health` reports OK (`nix flake check --no-build` passed)
- `clock/time sync` reports OK (NTP daemon active)
- `required commands` reports all commands available
- `container stack` reports Podman rootless ready
- `StateDD consistency` reports OK (all StateDD files present)
- `persistent VM` reports OK (domain exists)
- `safety guardrails` reports BLOCKED (no approval file)

## Evidence files

- `persistent-vm-doctor.json` — `lennert-doctor --json` inside the persistent VM
- `host-doctor.json` — `lennert-doctor --json` on the Fedora host

## Test results

- `make test-fast`: 34/34 passed
- `make test-vm-boot`: 9/9 passed
- `nix flake check --no-build`: passed
- `python3 scripts/check_state_docs.py --bootstrap-gate`: passed

## Result

BL-021 exit criteria met: `lennert-doctor` and `lennert-doctor --json` run without errors and report OK/WARN/MANUAL/BLOCKED/SKIP for every documented area, including VM mode detection and clock/time-sync health.
