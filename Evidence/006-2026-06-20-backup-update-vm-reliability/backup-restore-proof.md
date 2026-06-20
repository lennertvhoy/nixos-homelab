# Backup / Rollback / Restore Drill Proof (BL-016)

**Date:** 2026-06-20
**Tool:** restic
**Status:** local restore drill proven; real external target not configured

## Chosen tool

restic 0.18.1 is installed declaratively on `ff-nixos-replica-vm` via `modules/backup/default.nix`.

## Host-side verification

```bash
$ nix run nixpkgs#restic -- version
restic 0.19.0 compiled with go1.26.3 on linux/amd64

$ nix shell nixpkgs#restic -c ./scripts/bin/lennert-backup-demo
Backup/Restore Drill
====================
Tool:              restic 0.19.0 compiled with go1.26.3 on linux/amd64
Sample source:     /tmp/lennert-backup-demo.5br6GB/sample
Restored to:       /tmp/lennert-backup-demo.5br6GB/restored/sample
Repository:        /tmp/lennert-backup-demo.5br6GB/repo
Snapshot summary:
6f060b1a  2026-06-20 22:56:35  ff-fedora   demo        /tmp/lennert-backup-demo.5br6GB/sample  134 B
----------------------------------------------------------------------------------------------------
Timestamps shown in CEST timezone

Result:            matched

$ nix shell nixpkgs#restic -c ./scripts/bin/lennert-backup-status --json
{
  "overall": "WARN",
  "tool": "restic",
  "tool_version": "restic 0.19.0 compiled with go1.26.3 on linux/amd64",
  "module_enabled": false,
  "real_target_configured": false,
  "target_detail": "no real backup target configured",
  "note": "Run lennert-backup-demo for a non-destructive restore drill."
}
```

On the host, restic is available transiently via `nix run`/`nix shell`; the module marker `/etc/lennertnixos/backup-enabled` is naturally absent because this is not NixOS.

## Inside-VM verification

Captured from `ff-nixos-replica-vm` via SSH during the automated boot test:

```bash
$ lennert-backup-status --json
{
  "overall": "WARN",
  "tool": "restic",
  "tool_version": "restic 0.18.1 compiled with go1.26.3 on linux/amd64",
  "module_enabled": true,
  "real_target_configured": false,
  "target_detail": "no real backup target configured",
  "note": "Run lennert-backup-demo for a non-destructive restore drill."
}

$ lennert-backup-demo --json
{
  "tool": "restic",
  "tool_version": "restic 0.18.1 compiled with go1.26.3 on linux/amd64",
  "demo_status": "matched",
  "sample_dir": "/tmp/lennert-backup-demo.er9bIo/sample",
  "restore_dir": "/tmp/lennert-backup-demo.er9bIo/restored/sample",
  "repository": "/tmp/lennert-backup-demo.er9bIo/repo",
  "snapshot_summary": "46cda037  2026-06-20 22:58:42  ff-nixos-replica-vm  demo        /tmp/lennert-backup-demo.er9bIo/sample  134 B-------------------------------------------------------------------------------------------------------------",
  "note": "This was a temporary local drill. Real backups require a configured target."
}
```

## Doctor integration

Inside the VM, `lennert-doctor --json` reports:

```json
{"status": "WARN", "name": "backup status", "detail": "restic installed; no real backup target configured yet — run lennert-backup-demo"}
```

The status is `WARN` (not OK) because no real backup target is configured. This is the honest expected state.

## What is proven

- restic is installed on the NixOS VM.
- `lennert-backup-demo` creates a temporary sample, backs it up, restores it, and verifies the content matches.
- `lennert-backup-status` reports `WARN` when no real target is configured.
- Doctor reflects backup status honestly.

## What is deliberately not claimed

- Real external backup target is not configured.
- Real backup schedule, retention policy, and offsite recovery are follow-up work.

## Evidence files

- `Evidence/006-2026-06-20-backup-update-vm-reliability/vm-backup-status.json`
- `Evidence/006-2026-06-20-backup-update-vm-reliability/vm-backup-demo.json`
- `Evidence/006-2026-06-20-backup-update-vm-reliability/vm-doctor.json`
