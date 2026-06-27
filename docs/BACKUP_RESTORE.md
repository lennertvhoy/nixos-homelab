# Backup and Restore

This document describes the current backup posture for Lennert's NixOS Edition. It is intentionally honest: local restore drills are validated, but a real external backup target is not configured yet.

- Repository: `/home/ff/Documents/Projects/nixos-homelab`
- Backup tool: `restic`
- Local demo command: `lennert-backup-demo`
- Next backlog item: **BL-023** — configure a real backup target and restore plan.

---

## 1. Current status

- `restic` is installed in the NixOS configuration.
- `lennert-backup-status` reports the current backup tooling and target state.
- `lennert-backup-demo` performs a non-destructive local backup/restore drill in `/tmp`.
- A real external backup target (local NAS, cloud, or off-site) is **not configured**.
- `lennert-doctor` reports `backup status: WARN` because no real target exists.

This is acceptable for a KVM demo but not for a production bare-metal deployment.

---

## 2. What to back up

When a real target is configured, back up:

- `/home/ff/` — user data, code, SSH keys, and personal configuration.
- `/etc/nixos/` or the flake repository at `/home/ff/Documents/Projects/nixos-homelab` — the declarative system definition.
- `/var/lib/` — service state that is not reproducible from the flake (for example, Tailscale machine state if desired).
- Custom secrets stored outside the repo under a secrets manager or encrypted volume.

From the repository itself, back up:

- `flake.nix`, `flake.lock`, and all files under `hosts/`, `modules/`, `home/`, and `scripts/`.
- StateDD files: `STATUS.md`, `PROJECT_STATE.yaml`, `PROJECT_DNA.yaml`, `PROJECT_ADAPTER.yaml`, `NEXT_ACTIONS.md`, `BACKLOG.md`, `WORKLOG.md`.
- Evidence directories under `Evidence/`.

---

## 3. What not to back up

Do not back up:

- `/nix/store` — reproducible from the flake.
- The persistent VM disk `~/.local/share/libvirt/images/ff-nixos-replica-vm-persistent.qcow2` as a primary backup; it is a test bench, not a data store.
- Browser cache, build outputs, or `./result` symlinks.
- Plain-text secrets, API tokens, or `.env` files.

See [docs/SECRETS_AND_PERSONAL_STATE.md](docs/SECRETS_AND_PERSONAL_STATE.md) for the boundary between shareable configuration and private state.

---

## 4. Safe local test target concept

For testing backup/restore logic without touching real data, use the local drill:

```bash
lennert-backup-demo
```

What it does:

1. Creates a sample directory in `/tmp`.
2. Initializes a temporary restic repository in `/tmp`.
3. Backs up the sample directory.
4. Restores the sample directory to a second location.
5. Compares the original and restored contents.
6. Cleans up all temporary files.

This proves the `restic` binary, repository initialization, backup, restore, and verification pipeline work on this host.

---

## 5. Restore drill checklist

Use this checklist to verify restore capability after a real target is configured:

- [ ] Identify the restic repository location and password/secret.
- [ ] Confirm the repository is reachable from the target host.
- [ ] List snapshots: `restic -r <repo> snapshots`.
- [ ] Restore a small test path to `/tmp/restore-test/`.
- [ ] Compare checksums of restored files against the source.
- [ ] Restore a critical path (for example, `/home/ff`) to a staging location.
- [ ] Document the restore command used.
- [ ] Document how to access the repository password in an emergency.
- [ ] Schedule and test the restore drill regularly.

---

## 6. Current blockers

Before backup can be considered release-ready for bare metal:

1. **No real target configured.** The repo does not ship a default backup destination.
2. **No credential management.** Secrets for the backup target must be provided by the user.
3. **No schedule.** Automated backups are not yet defined.
4. **No bare-metal restore path.** Until bare-metal installation is supported, restore is only conceptual.

---

## 7. Next backlog item

**BL-023: Configure a real backup target and restore plan.**

Acceptance criteria for BL-023:

- A target backend is chosen (for example, local NAS via SFTP/SMB, S3-compatible object store, or another restic-supported backend).
- The target is configured in a way that does not commit secrets to the repository.
- `lennert-backup-status` reports `overall: OK` when the target is reachable.
- A restore drill is documented and executed successfully.
- The backup script or timer is integrated into the NixOS configuration.
- Rollback/restore steps are added to [docs/RELEASE.md](docs/RELEASE.md).

---

## 8. References

- [docs/BACKUP_AND_ROLLBACK.md](docs/BACKUP_AND_ROLLBACK.md) — broader rollback strategy.
- [docs/RELEASE.md](docs/RELEASE.md) — release criteria that include backup readiness.
- [docs/SECRETS_AND_PERSONAL_STATE.md](docs/SECRETS_AND_PERSONAL_STATE.md) — what stays private.
