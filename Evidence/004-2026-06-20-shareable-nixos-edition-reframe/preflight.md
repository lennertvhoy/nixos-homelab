# Preflight: Shareable NixOS Edition Reframe

**Date:** 2026-06-20
**Session goal:** Correct the project framing from "KVM functional parity / migration candidate" to "shareable NixOS Edition foundation" while preserving BL-007 to BL-012 implementation.

## Repo state at start

- **Repo root:** `/home/ff/Documents/Projects/nixos-homelab`
- **Starting branch:** `bl007-012-kvm-functional-parity-sprint`
- **Starting HEAD:** `c1228a9 BL-007 to BL-012: KVM functional parity sprint`
- **Remote:** `origin https://github.com/lennertvhoy/nixos-homelab.git`
- **Sprint branch push status:** pushed to origin
- **Main HEAD before integration:** `eacddd5 BL-006 follow-up: mark VM stopped after evidence capture`
- **Worktree anomaly:** one deleted file `Evidence/2026-06-19-nixos-base-vm-boot/gnome-desktop.png` (deleted locally, not staged). This old evidence folder is superseded by newer evidence and will be handled during cleanup.

## Evidence folder numbering

- Highest existing evidence folder: `Evidence/003-2026-06-20-kvm-functional-parity-sprint/`
- New evidence folder created: `Evidence/004-2026-06-20-shareable-nixos-edition-reframe/`

## Branch integration decision

- **Choice:** Merge the clean, pushed sprint branch into `main`, then create a new reframe branch from `main`.
- **Rationale:**
  - The sprint branch contains useful, verified work that should become part of the project baseline.
  - A product reframe is a coherent slice; doing it on a short-lived branch keeps `main` safe until verification is complete.
  - Fast-forward merge is possible because `main` is a direct ancestor of the sprint branch.
- **Planned branch flow:**
  1. `git checkout main`
  2. `git merge --ff-only bl007-012-kvm-functional-parity-sprint`
  3. `git checkout -b bl013-shareable-nixos-edition-reframe`
  4. Apply reframe changes, verify, commit.
  5. Merge reframe branch back into `main` and push both.

## Scope guardrails

- Do not back away from NixOS or flakes.
- Do not frame Fedora as the ongoing direction.
- Do not activate `ff-baremetal`.
- Do not copy secrets, SSH keys, API tokens, browser profiles, cookies, Tailscale state, `.env` files, or private credentials.
- Keep shareable public configuration cleanly separated from Lennert-private/manual setup.
- KVM validation remains mandatory; bare-metal activation remains forbidden until explicit human approval.
