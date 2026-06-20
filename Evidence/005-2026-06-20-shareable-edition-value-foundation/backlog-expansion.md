# Backlog Expansion: All 17 Value Features Added

**Date:** 2026-06-20
**Slice:** BL-015 Shareable NixOS Edition Value Foundation

## Action taken

Rewrote `BACKLOG.md` to add all 17 identified value features as explicit backlog items with stable IDs BL-016 through BL-032. Updated `NEXT_ACTIONS.md` to make BL-015 the active P0 slice and to queue the first follow-up items.

## Mapping of the 17 value features to backlog IDs

| # | Value feature | Backlog ID | BL-015 foundation delivered |
|---|---------------|------------|----------------------------|
| 1 | Role-based profiles | BL-019 | `modules/profiles/default.nix`, `docs/PROFILES.md` |
| 2 | First-run setup wizard | BL-020 | `lennert-first-run` script with `--dry-run` |
| 3 | Backup / rollback / restore drill | BL-016 | `docs/BACKUP_AND_ROLLBACK.md`, doctor backup status check |
| 4 | Doctor / health-check command | BL-021 | `lennert-doctor` script |
| 5 | Try-it / release path | BL-022 | Docs updated; release artifacts not built yet |
| 6 | Hardware compatibility scanner | BL-023 | `lennert-hw-scan` script |
| 7 | Install safety guardrails | BL-024 | Makefile guardrails + `.human-approved-baremetal` policy |
| 8 | Local documentation portal | BL-025 | `scripts/serve-docs.py`, `make docs-portal` |
| 9 | Update and maintenance workflow | BL-017 | Documented workflow; `make update-lock` not yet added |
| 10 | Secret onboarding framework | BL-026 | `docs/SECRET_ONBOARDING.md` |
| 11 | Classroom / trainer mode | BL-027 | `docs/TRAINER_MODE.md` |
| 12 | Homelab admin mode | BL-028 | `docs/HOMELAB_ADMIN_MODE.md`, homelab-admin profile packages |
| 13 | Local AI workstation mode | BL-029 | `docs/AI_WORKSTATION_MODE.md` |
| 14 | Data sync and personal files strategy | BL-030 | `docs/DATA_SYNC_AND_FILES.md` |
| 15 | Automated VM test suite | BL-018 | `scripts/test-vm-smoke.sh`, `docs/TESTING.md` |
| 16 | Accessibility / readability defaults | BL-031 | `docs/ACCESSIBILITY.md` |
| 17 | system-about / explain-my-system command | BL-032 | `lennert-system-about` script |

## Files changed

- `BACKLOG.md`
- `NEXT_ACTIONS.md`

## Verification

- `BACKLOG.md` now references BL-015 through BL-032.
- `NEXT_ACTIONS.md` references BL-015 as the active P0 item and BL-016/BL-017/BL-018 as P1/P2 follow-ups.
