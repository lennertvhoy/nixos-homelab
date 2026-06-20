# Documentation Summary: BL-016/017/018 Reliability Sprint

**Date:** 2026-06-20

## New docs

| File | Purpose |
|---|---|
| `docs/UPDATE_AND_MAINTENANCE.md` | Safe update workflow, rollback paths, promotion checklist |

## Updated docs

| File | Changes |
|---|---|
| `docs/BACKUP_AND_ROLLBACK.md` | Chose restic, restore drill, real target options, include/exclude lists, NixOS rollback vs file backup |
| `docs/TESTING.md` | Added `make test-fast`, `make test-vm-boot`, `make test-all`, environment overrides |
| `docs/COMMANDS.md` | Added `lennert-backup-status`, `lennert-backup-demo`, update workflow commands, test commands |
| `README.md` | Added maintenance workflow section |

## StateDD updates

| File | Changes |
|---|---|
| `STATUS.md` | New snapshot: backup/update/VM reliability foundation |
| `PROJECT_STATE.yaml` | Updated head placeholder, active problems, documentation list |
| `PROJECT_DNA.yaml` | Added `modules/backup/` to architecture, added BL-016/017/018 to deployment sequence |
| `PROJECT_ADAPTER.yaml` | Added backup/update/test workflow commands |
| `NEXT_ACTIONS.md` | Active work now BL-016/017/018 verification/closure |
| `BACKLOG.md` | BL-015/016/017/018 moved to DONE; remaining items renumbered to NEXT |
| `WORKLOG.md` | Appended BL-016/017/018 session entry |

## Evidence ledger

`docs/EVIDENCE_LOG.md` will receive entry `EV-2026-06-20-006` after final commit.
