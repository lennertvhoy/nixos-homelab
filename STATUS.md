# NixOS Homelab Status

**Updated At:** 2026-06-20 21:35 CEST
**Execution Mode:** bootstrap
**Project State:** kvm_functional_parity_candidate
**Public URL:** not configured

## Snapshot

- Flake-first NixOS 26.05 KVM replica at `/home/ff/Documents/Projects/nixos-homelab`.
- BL-007 container parity proven; BL-008 Tailscale running but needs manual auth.
- BL-009 gaming/media and BL-010 agent tooling package baselines present; remaining gaps are GPU validation and proprietary auth.
- BL-011 reproducible VM launch scripts proven; BL-012 parity dashboard published.
- Evidence captured in `Evidence/003-2026-06-20-kvm-functional-parity-sprint/`.
- Replica VM is running for human review on VNC `:1` and SSH `localhost:2222`.
- Bare-metal migration remains blocked until user-approved functional parity.

## Immediate Priorities

1. Human review of the running KVM replica.
2. Authenticate Tailscale inside the VM with `sudo tailscale up`.
3. Add Flathub remote and test Steam in a graphical session.
4. Resolve backups/rollback and user acceptance blockers before migration planning.

## Active Blockers

- User acceptance: the user has not yet approved functional parity.
- Backups/rollback: no backup target, restore procedure, or installation media.

## Notes

- Keep `STATUS.md` short; detailed facts live in `PROJECT_STATE.yaml` and `docs/PARITY_MATRIX.md`.
- Evidence artifacts live under `Evidence/<number>-<date>-<slug>/`.
