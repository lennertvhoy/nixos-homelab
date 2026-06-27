# Lennert's NixOS Edition Status

**Updated At:** 2026-06-27
**Execution Mode:** bootstrap
**Project State:** bl021b_doctor_clock_sync_verified
**Public URL:** https://github.com/lennertvhoy/nixos-homelab

## Snapshot

- Flake-first NixOS 26.05 configuration at `/home/ff/Documents/Projects/nixos-homelab`.
- BL-021B follow-up complete: `lennert-doctor` now includes a `clock/time sync` check (timezone, current time, NTP daemon status) and reports WARN when the VM has no active NTP daemon.
- BL-020.6 manual graphical UX smoke test complete inside `ff-nixos-replica-vm-persistent`: GDM login, GNOME desktop, Ghostty terminal, command suite, reboot persistence, and correct time verified; screenshots captured.
- The stale time observed by the CTO (`Jun 20 00:09`) was not reproduced; the guest reads time from the host RTC at boot.
- BL-020 first-run wizard verified and BL-019 role-based profiles implemented; capability modules are gated by profile options.
- Cross-platform contributor bootstrap script added at `scripts/bootstrap.sh` with `--dry-run` and explicit confirmation.
- Validation (fresh): `make test-fast` 34/34 passed, `make test-vm-boot` 9/9 passed, `nix flake check --no-build` passed, `check_state_docs.py --bootstrap-gate` passed.
- Bare-metal activation remains guarded and blocked until Lennert explicitly approves it.

## Immediate Priorities

1. Decide with the CTO lane whether to switch repo from `bootstrap` to `operating` mode.
2. Pick up BL-022 try-it / release path next.

## Active Blockers

- Bare-metal activation is guarded, not a migration blocker: `ff-baremetal` remains a placeholder.
- Gaming/GPU, proprietary AI CLIs, and Tailscale require manual auth or bare-metal validation.
- Real backup target is not configured; only the local restore drill is proven.
- The NixOS test VM has no NTP daemon; time is set from the host RTC at boot (documented and reported by `lennert-doctor`).

## Notes

- Keep `STATUS.md` short; detailed facts live in `PROJECT_STATE.yaml`, `docs/SHAREABILITY_MATRIX.md`, and `docs/PARITY_MATRIX.md`.
- Evidence artifacts live under `Evidence/<number>-<date>-<slug>/`.
