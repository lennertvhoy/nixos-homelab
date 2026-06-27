# NEXT_ACTIONS - Active Execution Queue

**Updated At:** 2026-06-27
**Execution Mode:** bootstrap
**Max Items:** 10

## Active Work

### P1 [BL-023] Hardware compatibility scanner hardening
Owner: CTO lane to prioritize; coding agent to implement.
Next: Extend `lennert-hw-scan` so it produces a stable, documented JSON report and verifies the host can run the KVM demo (CPU virt, KVM, RAM, disk). Capture evidence on the Fedora host.
Exit: A contributor can run `lennert-hw-scan` on their host and understand whether the repo's VM demo is likely to work there.

## Completed This Session

- [BL-022] **Try-it / release path**:
  - Added `make try-vm`, `make try-vm-start`, `make try-vm-status`, `make try-vm-stop`, and `make try-vm-reset` aliases wrapping the persistent VM scripts.
  - Hardened `lennert-doctor` with a `release_readiness` verdict (`PASS/WARN/BLOCKED/SKIP`), host/profile identity check, libvirt/KVM host readiness check, and a fixed Tailscale logged-out detection bug.
  - Added `lennert-doctor --json` structure validation to `scripts/test-vm-smoke.sh`.
  - Rebuilt the persistent VM `ff-nixos-replica-vm-persistent` to pick up the new `lennert-doctor`.
  - Verified live GDM time is current (Jun 27 15:19); the earlier `Jun 20 00:09` screenshot is stale evidence.
  - Created docs: `docs/TRY_IT_IN_KVM.md`, `docs/RELEASE.md`, `docs/TROUBLESHOOTING.md`, `docs/BACKUP_RESTORE.md`, `docs/assets/README.md`.
  - Updated docs: `README.md`, `docs/PERSISTENT_VM.md`, `docs/COMMANDS.md`.
  - Performed a clean-clone-like smoke test from `/tmp/nixos-homelab-smoke`.
  - Captured evidence under `Evidence/010-2026-06-27-bl022-try-it-release-path/`.
  - Updated StateDD files.
  - Verified (fresh): `make test-fast` 35/35 passed, `make test-vm-boot` 9/9 passed, `nix flake check --no-build` passed, `check_state_docs.py --bootstrap-gate` passed.

## Queue Rules

- Keep this file short.
- List only active, open work.
- Remove completed items immediately.
- Every active item must reference a backlog ID like `[BL-XXX]`.
- Include owner, next action, and exit criteria when items exist.
