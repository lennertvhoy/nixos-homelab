# Backup and Rollback Plan

A rollback plan is required before any bare-metal activation. This document lays out the strategy, the chosen tool, and the current status.

## NixOS rollback (built-in)

Every `nixos-rebuild switch` keeps the previous system generation as a boot entry. If a new build breaks something:

1. Reboot.
2. Select the previous generation in the bootloader.
3. You are back to the working system.

To make the rollback permanent:

```bash
sudo nixos-rebuild switch --flake .#ff-nixos-replica-vm --rollback
```

This is the first line of defense and works without any extra backup tool. It protects against bad system builds, but it does **not** restore personal files.

## Chosen backup tool: restic

This project uses **restic** as the first backup tool. It is fast, deduplicated, encrypted by default, and supports many backends through rclone or native integrations:

- Local disk or NAS
- S3 / Backblaze B2 / Wasabi
- SFTP / REST server
- Any rclone backend

The other candidate tools remain valid alternatives if your environment already uses them:

| Tool | Pros | Cons | Status |
|---|---|---|---|
| **restic** | Fast, deduplicated, many backends, encrypted by default | Snapshot/forget/restore model takes a little learning | **Selected** |
| **borg** | Mature, encrypted, compressed, append-only mode possible | Single-machine focused; repo format is specific | Alternative |
| **kopia** | Modern UI, policy-based retention, compression, encryption | Newer; CLI still evolving | Alternative |

## Backup tooling in the flake

The `modules/backup/default.nix` module installs restic on hosts that enable `lennertnixos.backup.enable`. The KVM demo host enables it by default.

## Backup commands

Check status:

```bash
lennert-backup-status
lennert-backup-status --json
```

Run a non-destructive restore drill:

```bash
lennert-backup-demo
lennert-backup-demo --json
```

The demo creates a temporary sample directory in `/tmp`, backs it up to a temporary local restic repository, restores it, compares the content, and cleans up. No personal files are touched and no secrets are committed.

## What to back up

| Path | Why | Notes |
|---|---|---|
| `/home/ff` | User files, home-manager dotfiles, manual config | The most important personal data |
| `/etc/nixos` or this repo clone | The flake itself | Already in Git; `git push` is a form of backup |
| `/var/lib` | Service state | Containers, libvirt VMs, Tailscale state if you keep it |
| `/root` | Root-only config if any | Usually small |

## What is NOT backed up by this plan

- Nix store (reproducible from the flake).
- Flatpak runtimes/apps (reinstall from Flathub).
- Steam games (re-download or use Steam cloud saves).
- Browser profiles (use browser sync or a password manager).
- Large media downloads and caches.
- Secrets — these should be handled separately with sops-nix, agenix, or a password manager.

## Real backup target options

Pick one of these and set it up manually. The shareable flake does not include a real backup target because credentials and endpoint details are private.

### Local external disk

```bash
export RESTIC_REPOSITORY=/mnt/backup-disk/ff-nixos-backup
export RESTIC_PASSWORD_FILE=/home/ff/.config/restic/password.txt
restic init
restic backup /home/ff /etc/nixos /var/lib
```

### Backblaze B2

```bash
export RESTIC_REPOSITORY=b2:bucket-name:path
export RESTIC_PASSWORD_FILE=/home/ff/.config/restic/password.txt
export B2_ACCOUNT_ID=...
export B2_ACCOUNT_KEY=...
restic init
restic backup /home/ff /etc/nixos /var/lib
```

### S3-compatible

```bash
export RESTIC_REPOSITORY=s3:https://s3.example.com/bucket/path
export RESTIC_PASSWORD_FILE=/home/ff/.config/restic/password.txt
export AWS_ACCESS_KEY_ID=...
export AWS_SECRET_ACCESS_KEY=...
restic init
restic backup /home/ff /etc/nixos /var/lib
```

### Mark a real target as configured

After you have a real repository, create a marker so `lennert-backup-status` reports OK:

```bash
sudo mkdir -p /etc/lennertnixos
sudo tee /etc/lennertnixos/backup-target <<EOF
RESTIC_REPOSITORY=/your/actual/repo
RESTIC_PASSWORD_FILE=/home/ff/.config/restic/password.txt
EOF
```

## Restore procedure

List snapshots:

```bash
restic snapshots
```

Restore the latest snapshot to a temporary location and compare before copying files back:

```bash
mkdir -p /tmp/restic-restore
restic restore latest --target /tmp/restic-restore --path /home/ff
# or restore a specific path:
# restic restore latest --target /tmp/restic-restore --include /home/ff/Documents
```

After verifying the restored files, copy them into place. For `/home/ff`, do this as the `ff` user or preserve ownership carefully.

## Recovery after a bad rebuild

1. Use NixOS generation rollback to boot the previous working system.
2. If personal files were lost, restore from restic.
3. If the flake itself is broken, revert the bad commit or checkout a known-good version:

```bash
git log --oneline -10
git revert <bad-commit>
# or
git checkout <good-commit>
```

4. Rebuild:

```bash
sudo nixos-rebuild switch --flake .#ff-nixos-replica-vm
```

## NixOS rollback vs file backup

| Scenario | Use |
|---|---|
| Bad system build, boot problem, broken service | NixOS generation rollback |
| Deleted personal files, corrupted home directory, disk failure | File backup restore (restic) |
| Bad flake commit | `git revert` / `git checkout` |
| Complete disk loss | Reinstall NixOS from installation media, then restore from restic |

## Restore rehearsal

Run the built-in drill before relying on any real backup:

```bash
lennert-backup-demo
```

It proves that restic can initialize, backup, restore, and that restored content matches the original.

## Rollback checklist before bare metal

- [ ] Backup target chosen and reachable.
- [ ] First backup completed successfully.
- [ ] Restore rehearsal passed (`lennert-backup-demo`).
- [ ] NixOS installation media ready (USB or ISO).
- [ ] `make install-baremetal` guard instructions read and understood.
- [ ] Explicit human approval from Lennert.

## Current status

- **Backup tool:** restic is installed declaratively on `ff-nixos-replica-vm`.
- **Restore drill:** proven via `lennert-backup-demo` (local temporary repo).
- **Real backup target:** not configured by default; must be set up manually with private credentials.
- **NixOS rollback:** documented and built-in.

## Next steps

1. Run `lennert-backup-demo` to confirm the restore drill works on your host.
2. Choose a real backup target and configure it manually.
3. Create `/etc/lennertnixos/backup-target` so `lennert-backup-status` reports OK.
4. Run the first real backup and document the schedule.
