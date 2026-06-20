# Test Summary: BL-016/017/018 Reliability Sprint

**Date:** 2026-06-20
**Slice:** BL-016 Backup/restore drill, BL-017 Update workflow, BL-018 Automated VM tests

## Commands run

```bash
make check
nix flake check
make build-vm
make test-vm-smoke
make test-fast
make test-vm-boot
make test-all
make update-check
make update-build-vm
make update-promote
nix run nixpkgs#restic -- version
nix shell nixpkgs#restic -c ./scripts/bin/lennert-backup-demo
nix shell nixpkgs#restic -c ./scripts/bin/lennert-backup-status --json
./scripts/bin/lennert-system-about --json
./scripts/bin/lennert-doctor --json
./scripts/bin/lennert-hw-scan --json
./scripts/bin/lennert-first-run --dry-run
```

## Results

| Check | Result |
|---|---|
| `make check` | PASSED |
| `nix flake check` | PASSED |
| `make build-vm` | PASSED |
| `make test-vm-smoke` | PASSED (21/21) |
| `make test-fast` | PASSED (21/21) |
| `make test-vm-boot` | PASSED (9/9) |
| `make test-all` | PASSED (30/30) |
| `make update-check` | PASSED |
| `make update-build-vm` | PASSED |
| `make update-promote` | Printed checklist, did not push |
| `restic --version` (host via nix) | restic 0.19.0 |
| `lennert-backup-demo` (host via nix shell) | matched |
| `lennert-backup-status --json` (host) | WARN, no real target |
| Host command suite smoke | PASSED |
| Inside-VM command suite via `make test-vm-boot` | PASSED |

## Notes

- `make test-vm-smoke` remains the fast host-side test.
- `make test-vm-boot` boots the VM, runs SSH checks, and shuts down cleanly.
- `make test-all` runs both.
- `make update-promote` is a no-op checklist printer, as required.
