# Command Suite Integration Proof (Workstream E)

**Date:** 2026-06-20
**Status:** Commands updated to reference backup, update, and test workflows

## Host-side smoke

```bash
$ ./scripts/bin/lennert-system-about --json
{
  "product": "Lennert's NixOS Edition",
  "nixos_version": "unknown",
  "hostname": "ff-fedora",
  "flake_host": "unknown",
  "enabled_profile": "unknown",
  "installed_modules": ["desktop","devtools","containers","remote","gaming","virtualization","lennert-cli"],
  "baremetal_status": "BLOCKED",
  "docs_portal": "http://127.0.0.1:8088",
  "repo_url": "https://github.com/lennertvhoy/nixos-homelab"
}

$ ./scripts/bin/lennert-doctor --json | jq '.checks[] | select(.name | contains("backup","update","VM boot"))'
{"status":"SKIP","name":"backup status","detail":"lennert-backup-status not available"}
{"status":"OK","name":"update workflow","detail":"docs/UPDATE_AND_MAINTENANCE.md and make targets present"}
{"status":"OK","name":"VM boot test","detail":"scripts/test-vm-boot.sh available; run make test-vm-boot"}

$ ./scripts/bin/lennert-hw-scan --json | jq '.cpu'
{
  "model": "AMD Ryzen 9 7900X3D 12-Core Processor",
  "architecture": "x86_64",
  "virtualization_extensions": "yes"
}

$ ./scripts/bin/lennert-first-run --dry-run | tail -15
--- Backup, updates, and documentation ---
Backup status:           lennert-backup-status
Backup/restore drill:    lennert-backup-demo
Update workflow:         docs/UPDATE_AND_MAINTENANCE.md
                         make update-check / make update-build-vm / make update-test-vm
Local docs portal:       make docs-portal  (http://127.0.0.1:8088)
Testing:                 make test-vm-smoke / make test-vm-boot / make test-all
```

## Inside-VM proof

`lennert-system-about` inside the VM now lists backup/update/test commands:

```text
Useful commands
---------------
  lennert-system-about    This summary
  lennert-doctor          Health check report
  lennert-hw-scan         Hardware compatibility scan
  lennert-first-run       First-run setup wizard (--dry-run recommended)
  lennert-backup-status   Backup tooling/target status
  lennert-backup-demo     Non-destructive backup/restore drill
  make build-vm           Build the KVM demo VM
  make run-vm             Run the VM in desktop/VNC mode
  make test-vm-smoke      Fast host-side smoke tests
  make test-vm-boot       Automated VM boot test
  make test-all           Run all tests
  make update-check       Run hygiene and flake checks
  make update-build-vm    Build the VM as part of an update
  make update-test-vm     Boot-test the VM as part of an update
  make update-promote     Print the promotion checklist
  make docs-portal        Serve local documentation on http://127.0.0.1:8088
```

`lennert-doctor --json` inside the VM reports:

```json
{"status": "WARN", "name": "backup status", "detail": "restic installed; no real backup target configured yet — run lennert-backup-demo"}
{"status": "OK", "name": "update workflow", "detail": "update workflow foundation installed; run from repo for make targets"}
{"status": "OK", "name": "VM boot test", "detail": "automated VM boot test foundation installed; run from repo with make test-vm-boot"}
```

## What is proven

- `lennert-system-about` mentions backup, update, and test commands.
- `lennert-doctor` includes backup restore-drill status, update workflow availability, and VM boot test availability.
- `lennert-first-run` points users to backup setup, update workflow, docs portal, and test commands.
- `lennert-hw-scan` does not collect serial numbers or MAC addresses.

## Evidence files

- `Evidence/006-2026-06-20-backup-update-vm-reliability/vm-system-about.txt`
- `Evidence/006-2026-06-20-backup-update-vm-reliability/vm-doctor.json`
- `Evidence/006-2026-06-20-backup-update-vm-reliability/vm-first-run.txt`
- `Evidence/006-2026-06-20-backup-update-vm-reliability/vm-hw-scan.json`
