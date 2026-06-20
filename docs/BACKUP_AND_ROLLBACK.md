# Backup and Rollback Plan

A rollback plan is required before any bare-metal activation. This document lays out the strategy and current status.

## NixOS rollback (built-in)

Every `nixos-rebuild switch` keeps the previous system generation as a boot entry. If a new build breaks something:

1. Reboot.
2. Select the previous generation in the bootloader.
3. You are back to the working system.

To make the rollback permanent:

```bash
sudo nixos-rebuild switch --flake .#ff-nixos-replica-vm --rollback
```

This is the first line of defense and works without any extra backup tool.

## Backup tool evaluation

| Tool | Pros | Cons | Status |
|---|---|---|---|
| **restic** | Fast, deduplicated, many backends (S3, B2, rclone, local), encrypted by default | Requires learning snapshot/forget/restore model | Candidate |
| **borg** | Mature, encrypted, compressed, append-only mode possible | Single-machine focused; repo format is specific | Candidate |
| **kopia** | Modern UI, policy-based retention, compression, encryption | Newer; CLI still evolving | Candidate |

No final choice has been made. The recommendation is to start with **restic** for offsite + local snapshots because it is widely documented and integrates with rclone.

## What to back up

- `/home/ff` — user files, dotfiles managed by home-manager, and manual config.
- `/etc/nixos` — the flake (or the repo clone). The flake is already in Git, so `git push` is a form of backup.
- `/var/lib` — service state that matters (containers, libvirt VMs, Tailscale state if you keep it).
- `/root` if you stored anything there.

## What is NOT backed up by this plan

- Nix store (reproducible from the flake).
- Flatpak runtimes/apps (reinstall from Flathub).
- Steam games (re-download or use Steam cloud saves).
- Browser profiles (use browser sync or a password manager).
- Large media downloads and caches.

## Backup status check

Run:

```bash
lennert-doctor
```

The `backup status` line reports whether a backup tool is installed and configured.

## Restore rehearsal (to do)

Before relying on any backup tool, perform a restore rehearsal:

1. Back up a small test directory.
2. Restore it to a temporary location.
3. Verify the restored files match the originals.
4. Document the exact restore commands in this file.

## Rollback checklist before bare metal

- [ ] Backup target chosen and reachable.
- [ ] First backup completed successfully.
- [ ] Restore rehearsal passed.
- [ ] NixOS installation media ready (USB or ISO).
- [ ] `make install-baremetal` guard instructions read and understood.
- [ ] Explicit human approval from Lennert.

## Next steps

1. Pick restic, borg, or kopia after a small proof-of-concept.
2. Add a backup configuration module or script.
3. Run a restore rehearsal and capture evidence.
4. Update this document with the chosen tool and commands.
