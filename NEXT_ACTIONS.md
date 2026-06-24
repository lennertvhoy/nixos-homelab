# NEXT_ACTIONS - Active Execution Queue

**Updated At:** 2026-06-20
**Execution Mode:** bootstrap
**Max Items:** 10

## Active Work

### P1 [BL-019] Role-based profiles
Owner: CTO lane to prioritize; coding agent to implement the agreed slice.
Next: Expand `modules/profiles/` with minimal, daily-desktop, developer, homelab-admin, gaming-media, ai-agent-workstation, trainer/classroom profiles.
Exit: A profile can be selected at build time and the VM still boots and passes `make test-all`.

## Completed This Session

- Reconciled BL-015 final HEAD contradiction and updated StateDD.
- Added `modules/backup/default.nix` with restic.
- Added `scripts/bin/lennert-backup-status` and `scripts/bin/lennert-backup-demo`.
- Updated `lennert-doctor`, `lennert-system-about`, and `lennert-first-run` for backup/update/test integration.
- Added `docs/UPDATE_AND_MAINTENANCE.md` and Makefile update workflow targets.
- Added `scripts/test-vm-boot.sh` and Makefile test targets (`test-fast`, `test-vm-boot`, `test-all`).
- Updated `docs/BACKUP_AND_ROLLBACK.md`, `docs/TESTING.md`, `docs/COMMANDS.md`, and `README.md`.
- Verified: `make test-all` 30/30 passed; `make update-check` and `make update-build-vm` passed; host `lennert-backup-demo` matched.
- Committed and pushed BL-016/017/018 slice to origin/main (HEAD `103defc`).

## Queue Rules

- Keep this file short.
- List only active, open work.
- Remove completed items immediately.
- Every active item must reference a backlog ID like `[BL-XXX]`.
- Include owner, next action, and exit criteria when items exist.
