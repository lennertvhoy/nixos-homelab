# Preflight: BL-015 Shareable Edition Value Foundation

**Date:** 2026-06-20
**Repo:** /home/ff/Documents/Projects/nixos-homelab
**Branch:** main
**HEAD:** 7ffcf73eb29e021befcf164f5869e267d32c8063
**Remote:** origin https://github.com/lennertvhoy/nixos-homelab.git
**origin/main:** 7ffcf73eb29e021befcf164f5869e267d32c8063 (up to date with local main)
**Previous evidence folder:** Evidence/004-2026-06-20-shareable-nixos-edition-reframe
**This evidence folder:** Evidence/005-2026-06-20-shareable-edition-value-foundation

## Worktree status at start

```text
clean
```

## Highest existing evidence folder

`Evidence/004-2026-06-20-shareable-nixos-edition-reframe`

## Starting baseline

- `main` contains the BL-007 to BL-012 functional parity sprint and the BL-013 shareable NixOS Edition reframe.
- `Makefile` has safe demo targets only: `check`, `build-vm`, `run-vm`, `run-vm-nested`, `run-vm-ssh`, `run-vm-headless`, `clean`.
- No command suite, safety guardrails, docs portal, role profiles, or VM test suite exist yet.
- Bare-metal activation remains guarded and blocked.

## Scope for this session

1. Expand the backlog with all 17 identified value features.
2. Implement the foundation:
   - `lennert-system-about`, `lennert-doctor`, `lennert-hw-scan`, `lennert-first-run` command suite
   - Makefile guardrails that refuse dangerous targets by default
   - Local docs portal foundation
   - Role profile module and `docs/PROFILES.md` foundation
   - Supporting docs: backup/rollback, secret onboarding, data sync, trainer mode, homelab admin mode, AI workstation mode, accessibility
   - Automated VM test suite foundation
3. Update all StateDD files and evidence ledger.
4. Verify with `nix flake check`, VM build, VM smoke, and command tests.
5. Commit, push, and end with a clean worktree.
