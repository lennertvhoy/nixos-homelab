# Branch Integration: Sprint → Main → Reframe Branch

**Date:** 2026-06-20

## Integration path chosen

1. `git checkout main`
2. `git merge --ff-only bl007-012-kvm-functional-parity-sprint`
3. `git checkout -b bl013-shareable-nixos-edition-reframe`

## Result

- **main HEAD after merge:** `c1228a9 BL-007 to BL-012: KVM functional parity sprint`
- **main vs origin/main:** ahead by 1 (the fast-forward merge that brings main up to the sprint branch)
- **Reframe branch:** `bl013-shareable-nixos-edition-reframe` at `c1228a9`
- **Previous sprint branch preserved:** `bl007-012-kvm-functional-parity-sprint` at `c1228a9` (still on origin)
- **Worktree status after branch setup:** clean except for the new `Evidence/004-...` folder

## Rationale

The sprint branch was clean, pushed, and a direct descendant of `main`, so a fast-forward merge was the safest way to preserve all BL-007 to BL-012 work in the mainline. A new branch was created for the reframe so the product-direction changes can be reviewed and verified as a coherent slice before becoming the new baseline.

## Worktree note

The old evidence file `Evidence/2026-06-19-nixos-base-vm-boot/gnome-desktop.png` was showing as deleted in the working tree at session start. It was restored from HEAD to keep the existing evidence ledger intact; the newer evidence folders supersede it for current claims.
