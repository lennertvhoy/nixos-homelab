# Data Sync and Personal Files Strategy

The NixOS Edition does not manage your personal files. This document describes how to keep them safe, synced, and separate from the shareable flake.

## Recommended folder layout

```
/home/ff/
├── Documents/      # important personal documents
├── Projects/       # git repositories and coding projects
├── Backups/        # local backup snapshots (exclude from sync if large)
├── Downloads/      # transient downloads — clean up regularly
├── Media/          # large media (photos, videos, music)
└── Sync/           # Syncthing or rclone target
```

## Sync options

| Tool | Use case | Notes |
|---|---|---|
| **Syncthing** | Continuous peer-to-peer sync between devices | Good for Documents/Projects; runs as a user service. |
| **rclone** | Cloud storage sync (S3, B2, Google Drive, OneDrive, etc.) | Good for backups and large media archives. |
| **Nextcloud** | Self-hosted file sync and collaboration | Requires a Nextcloud server. |
| **Google Drive** | Proprietary cloud sync | Use the web interface or a third-party client; no official Linux client in the flake. |

## Backup boundaries

**Include in backups:**

- `~/Documents`
- `~/Projects` (except build artifacts and `.git` if you push to remotes)
- `~/.config` for application settings not managed by home-manager
- `~/.local/share` for important app data
- `/etc/nixos` or the repo clone

**Exclude from backups:**

- `~/Downloads` (transient)
- `~/.cache`
- `~/.local/share/Trash`
- Build outputs (`target/`, `node_modules/`, `.venv/`)
- Large media if already synced elsewhere
- VM images and container layers

## Downloads cleanup

Add a weekly habit or cron job:

```bash
find ~/Downloads -type f -mtime +30 -delete
```

Or review Downloads manually before backups.

## Dotfiles separation

- Home-manager in this repo manages the shareable shell and app configuration.
- Personal overrides (e.g., private git config, SSH config) belong in `~/.gitconfig.local` or `~/.ssh/config` and are not committed.

## Large media exclusion

Keep large media in a separate folder (`~/Media` or an external drive). Do not let it bloat sync targets or backups.

## Next steps

1. Choose a primary sync tool (Syncthing for local devices, rclone for cloud).
2. Decide what folders are in the sync set.
3. Configure the tool declaratively or document the manual steps.
4. Add a backup status check to `lennert-doctor` once a backup target exists.
