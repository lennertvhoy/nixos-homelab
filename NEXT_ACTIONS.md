# NEXT_ACTIONS - Active Execution Queue

**Updated At:** 2026-06-20
**Execution Mode:** bootstrap
**Max Items:** 10

## Active Work

### P0 [BL-015] Shareable NixOS Edition Value Foundation
Owner: coding agent
Next:
1. Implement `scripts/bin/` command suite: `lennert-system-about`, `lennert-doctor`, `lennert-hw-scan`, `lennert-first-run`.
2. Add `modules/lennert-cli/default.nix` and wire it into `ff-nixos-replica-vm`.
3. Add Makefile guardrails for `switch`, `install-baremetal`, `format-disk`.
4. Add local docs portal (`scripts/serve-docs.py`, `make docs-portal`).
5. Add role profile module foundation (`modules/profiles/default.nix`, `docs/PROFILES.md`).
6. Add supporting docs: BACKUP_AND_ROLLBACK, SECRET_ONBOARDING, DATA_SYNC_AND_FILES, TRAINER_MODE, HOMELAB_ADMIN_MODE, AI_WORKSTATION_MODE, ACCESSIBILITY, COMMANDS, TESTING.
7. Add VM smoke test foundation (`scripts/test-vm-smoke.sh`, `make test-vm-smoke`).
8. Update StateDD files and evidence ledger.
9. Run `nix flake check`, build VM, boot, and verify commands inside VM.
10. Commit, push, and hand off.
Exit: `nix flake check` passes, VM builds and boots, new commands produce useful output inside VM, Makefile dangerous targets refuse, `make check` passes, worktree clean, branch pushed.

### P1 [BL-016] Backup / rollback / restore drill
Owner: coding agent / CTO
Next: Choose backup tool after documenting restic/borg/kopia trade-offs; add restore rehearsal instructions and doctor backup status check.
Exit: A new user can read docs/BACKUP_AND_ROLLBACK.md and run a non-destructive backup status check.

### P1 [BL-017] Update and maintenance workflow
Owner: coding agent
Next: Document the flake.lock update → build → test VM → promote → rollback workflow; add a `make update-lock` helper if safe.
Exit: A maintainer can follow the documented workflow without guessing the sequence.

### P2 [BL-018] Automated VM test suite
Owner: coding agent
Next: Expand `scripts/test-vm-smoke.sh` to boot the VM, run SSH checks, and exit cleanly without flakiness.
Exit: `make test-vm-smoke` runs bounded host-side checks and reports pass/fail.

## Completed This Session

- Read required state/docs/evidence files and confirmed clean baseline.
- Expanded `BACKLOG.md` with all 17 value features (BL-016 through BL-032).
- Created `Evidence/005-2026-06-20-shareable-edition-value-foundation/` preflight.

## Queue Rules

- Keep this file short.
- List only active, open work.
- Remove completed items immediately.
- Every active item must reference a backlog ID like `[BL-XXX]`.
- Include owner, next action, and exit criteria when items exist.
