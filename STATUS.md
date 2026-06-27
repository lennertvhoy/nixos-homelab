# Lennert's NixOS Edition Status

**Updated At:** 2026-06-27
**Execution Mode:** bootstrap
**Project State:** bl022_try_it_release_path_complete
**Public URL:** https://github.com/lennertvhoy/nixos-homelab

## Snapshot

- BL-022 try-it / release path is complete: external contributors can clone, run `make test-fast`, `make build-vm`, and `make try-vm` to reach the persistent libvirt VM.
- New docs: `docs/TRY_IT_IN_KVM.md`, `docs/RELEASE.md`, `docs/TROUBLESHOOTING.md`, `docs/BACKUP_RESTORE.md`, `docs/assets/README.md`; updated `README.md`, `docs/PERSISTENT_VM.md`, `docs/COMMANDS.md`.
- New make targets: `try-vm`, `try-vm-start`, `try-vm-status`, `try-vm-stop`, `try-vm-reset` wrap the existing persistent VM scripts safely.
- `lennert-doctor` now reports `release_readiness: PASS/WARN/BLOCKED/SKIP` plus blockers/warnings, and includes host/profile identity and libvirt/KVM host readiness checks.
- Persistent VM `ff-nixos-replica-vm-persistent` was rebuilt with the new doctor; live GDM shows the current date/time (Jun 27 15:19). The earlier `Jun 20 00:09` screenshot is stale evidence.
- Validation (fresh): `make test-fast` 35/35 passed, `make test-vm-boot` 9/9 passed, `nix flake check --no-build` passed, `check_state_docs.py --bootstrap-gate` passed.
- Bare-metal activation remains guarded and blocked until Lennert explicitly approves it.

## Immediate Priorities

1. Decide with the CTO lane whether the project is ready to switch from `bootstrap` to `operating` mode.
2. Pick up BL-023 hardware compatibility scanner next.

## Active Blockers

- Bare-metal activation is guarded, not a migration blocker: `ff-baremetal` remains a placeholder.
- Gaming/GPU, proprietary AI CLIs, and Tailscale require manual auth or bare-metal validation.
- Real backup target is not configured; only the local restore drill is proven.
- The NixOS test VM has no NTP daemon; time is set from the host RTC at boot (documented and reported by `lennert-doctor`).

## Notes

- Keep `STATUS.md` short; detailed facts live in `PROJECT_STATE.yaml`, `docs/SHAREABILITY_MATRIX.md`, and `docs/PARITY_MATRIX.md`.
- Evidence artifacts live under `Evidence/<number>-<date>-<slug>/`.
