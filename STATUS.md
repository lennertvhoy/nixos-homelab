# Lennert's NixOS Edition Status

**Updated At:** 2026-07-14T00:00:00+02:00
**Execution Mode:** bootstrap
**Project State:** bl024_install_safety_migration_readiness
**Public URL:** https://github.com/lennertvhoy/nixos-homelab

## Snapshot

- BL-024 install safety guardrails and migration readiness gate are implemented.
- Dangerous Makefile targets (`switch`, `install-baremetal`, `format-disk`) delegate to `scripts/guard_action.py` and refuse by default.
- Scoped approval files live under `.local-approvals/` (gitignored); example template committed; `ff-baremetal` remains guarded.
- New safe targets and commands: `make safety-check`, `make migration-readiness`, `make build-host-dry-run`, `make eval-host`, `make vm-virt-manager`, `lennert-migration-readiness`.
- `lennert-doctor` reports install safety policy, approval state, and migration readiness; `lennert-hw-scan` exit semantics corrected.
- Backup preflight documented: real migration stays blocked until a real backup target and restore drill exist; public workflow terminology now uses StateSpec and State-Centric Engineering while legacy `statedd-*` machine identifiers remain compatible.
- Validation: `make test-fast`, `make test-vm-boot`, `nix flake check --no-build`, and `check_state_docs.py --bootstrap-gate` pass.

## Immediate Priorities

1. Review BL-024 evidence and StateSpec updates.
2. Pick up BL-025 local documentation portal next.

## Active Blockers

- Bare-metal activation remains guarded; `ff-baremetal` is still a placeholder.
- Real backup target is not configured; migration readiness reports BLOCKED.
- Gaming/GPU, proprietary AI CLIs, and Tailscale require manual auth or bare-metal validation.
