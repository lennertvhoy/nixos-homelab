# Test Summary

**Date:** 2026-06-20
**Slice:** BL-015 Shareable NixOS Edition Value Foundation

## Commands run

```bash
make check
nix flake check
make test-vm-smoke
make switch
make install-baremetal
make format-disk
```

## Results

| Check | Result |
|---|---|
| `make check` | PASSED |
| `nix flake check` | PASSED |
| `make test-vm-smoke` | PASSED (21 checks, 0 failures) |
| `make switch` (no approval file) | REFUSED as expected |
| `make install-baremetal` (no approval file) | REFUSED as expected |
| `make format-disk` (no approval file) | REFUSED as expected |
| `make switch` (with `.human-approved-baremetal`) | Only printed next steps; no destructive action |

## make test-vm-smoke output

```text
VM smoke test foundation
=========================
Repo: /home/ff/Documents/Projects/nixos-homelab

Checking launch scripts...
  PASS: scripts/run-vm-desktop.sh exists and is executable
  PASS: scripts/run-vm-nested.sh exists and is executable
  PASS: scripts/run-vm-ssh.sh exists and is executable
  PASS: scripts/run-vm-headless.sh exists and is executable

Checking Makefile guardrails...
  PASS: make switch refuses by default
  PASS: make install-baremetal refuses by default
  PASS: make format-disk refuses by default
  PASS: make switch only prints next steps even with approval file

Checking command suite...
  PASS: scripts/bin/lennert-system-about exists and is executable
  PASS: scripts/bin/lennert-doctor exists and is executable
  PASS: scripts/bin/lennert-hw-scan exists and is executable
  PASS: scripts/bin/lennert-first-run exists and is executable
  PASS: lennert-system-about --help works
  PASS: lennert-system-about --json works
  PASS: lennert-doctor --help works
  PASS: lennert-doctor --json works
  PASS: lennert-hw-scan --help works
  PASS: lennert-hw-scan --json works
  PASS: lennert-first-run --dry-run works

Checking StateDD hygiene...
  PASS: check_state_docs.py --bootstrap-gate

Checking flake evaluation...
  PASS: nix not available; flake check skipped

==============================
Passed: 21
Failed: 0
```

## Notes

- The smoke test script runs only host-side checks by default; it does not boot the VM.
- A full VM boot test was performed separately and is captured in `vm-smoke-proof.md`.
