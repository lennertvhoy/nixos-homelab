# Preflight: BL-016 + BL-017 + BL-018 Reliability Sprint

**Date:** 2026-06-20
**Agent:** Kimi Code 2.7
**Repo:** /home/ff/Documents/Projects/nixos-homelab
**Evidence folder:** /home/ff/Documents/Projects/nixos-homelab/Evidence/006-2026-06-20-backup-update-vm-reliability/

## Required read order completed

1. AGENTS.md — bootstrap mode, read order, hygiene rules
2. STATUS.md — BL-015 complete, next slice backup/update/test
3. PROJECT_STATE.yaml — structured current truth (HEAD stale, see reconciliation)
4. PROJECT_DNA.yaml — architecture lock, shareable NixOS Edition
5. PROJECT_ADAPTER.yaml — workflow commands, dangerous targets guarded
6. NEXT_ACTIONS.md — BL-015 active P0, BL-016/017/018 queued
7. BACKLOG.md — BL-016 through BL-032 value features listed
8. WORKLOG.md — append-only history through BL-015
9. docs/EVIDENCE_LOG.md — ledger through EV-2026-06-20-005
10. README.md — primary user guide
11. docs/PRODUCT_VISION.md — shareable NixOS Edition foundation
12. docs/SHAREABILITY_MATRIX.md — public/private/partial/guarded boundary
13. docs/SECRETS_AND_PERSONAL_STATE.md — secret boundary
14. docs/SECRET_ONBOARDING.md — first-run auth checklist
15. docs/BACKUP_AND_ROLLBACK.md — existing backup/rollback plan (to extend)
16. docs/TESTING.md — existing testing foundation (to extend)
17. docs/COMMANDS.md — command suite reference
18. Evidence/005/.../final-status.md — BL-015 final status (stale HEAD noted)
19. Evidence/005/.../test-summary.md — BL-015 21/21 host-side smoke tests
20. Evidence/005/.../vm-smoke-proof.md — inside-VM command suite proof

## Host and repo identity

```bash
$ pwd
/home/ff/Documents/Projects/nixos-homelab

$ git branch --show-current
main

$ git rev-parse HEAD
c09dfb2e6bed6df98b3e6219a3b8cb2cff1e76da

$ git log --oneline -5
c09dfb2 chore(evidence): update BL-015 final-status with push and HEAD
24ce310 chore(state): record BL-015 final HEAD in StateDD
4e74aaa BL-015: Shareable NixOS Edition Value Foundation
7ffcf73 chore(state): update PROJECT_STATE.yaml with final HEAD and runtime identity
69963d3 chore(evidence): record final git state in BL-013 final-status.md

$ git status --short
(empty)

$ git remote -v
origin	https://github.com/lennertvhoy/nixos-homelab.git (fetch)
origin	https://github.com/lennertvhoy/nixos-homelab.git (push)

$ git ls-remote origin main
c09dfb2e6bed6df98b3e6219a3b8cb2cff1e76da	refs/heads/main
```

## Starting state

- Worktree clean.
- Local `main` and `origin/main` both at `c09dfb2e6bed6df98b3e6219a3b8cb2cff1e76da`.
- Highest evidence folder before this sprint: `005-2026-06-20-shareable-edition-value-foundation`.
- New evidence folder created: `006-2026-06-20-backup-update-vm-reliability/`.

## HEAD contradiction

- Uploaded `final-status.md` (at commit `24ce310`) said final HEAD `24ce3102ac515c59c7003c1784206b1b51b27dec`.
- Pasted handoff said final HEAD `c09dfb2e6bed6df98b3e6219a3b8cb2cff1e76da`.
- Verified truth: local and origin `main` are both `c09dfb2...`.
- Commit `c09dfb2` is a follow-up evidence/state chore that updated `Evidence/005/.../final-status.md` after `24ce310`, so the true BL-015 final HEAD is `c09dfb2`.
- `PROJECT_STATE.yaml` still references `4e74aaa` (stale); corrected in this slice.
- `Evidence/005/.../final-status.md` still references `24ce310` (stale); corrected in this slice.

See `head-reconciliation.md` in this folder for the full resolution.
