# Evidence: BL-024 Install Safety Guardrails + Migration Readiness Gate

## Claims

1. Dangerous Makefile targets (`switch`, `switch-host`, `install`, `install-baremetal`, `format-disk`) refuse by default.
2. The guard script supports scoped, expiring approval files and rejects malformed/wrong-scope approvals.
3. `lennert-migration-readiness` reports the current blocked/warn state correctly.
4. `lennert-doctor` reports install safety policy status and bare-metal approval state.
5. `lennert-hw-scan` returns exit 1 for completed-with-warnings/blockers, reserving exit 2 for true scanner failure.

## Verification Log

| Check | Command | Result |
|---|---|---|
| Clean worktree / HEAD | `git status --porcelain && git rev-parse HEAD` | see `baseline-gate.log` |
| Fast tests | `make test-fast` | Passed: 41, Failed: 0 |
| VM boot test | `make test-vm-boot` | Passed: 9, Failed: 0 |
| Flake check | `nix flake check --no-build .` | all checks passed |
| StateDD gate | `python3 scripts/check_state_docs.py --bootstrap-gate` | PASSED |
| Safety check | `make safety-check` | APPROVED |
| Migration readiness text | `lennert-migration-readiness` | BLOCKED (expected) |
| Migration readiness JSON | `lennert-migration-readiness --json` | valid JSON, BLOCKED |
| Guard refusal | `make switch`, `make install-baremetal`, `make format-disk DISK=/dev/nvme0n1` | refused |
| Guard approval | `python3 scripts/guard_action.py --action switch --host ff-nixos-replica-vm` | APPROVED with scoped approval file |
| Doctor | `lennert-doctor`, `lennert-doctor --json` | overall BLOCKED, release readiness PASS |
| Hardware scan host | `lennert-hw-scan`, `lennert-hw-scan --json` | PASS, exit 0 |
| Persistent VM status | `make vm-persistent-status` | running |

## Closure State

- [x] Baseline gate captured
- [x] Safety policy documented
- [x] Guard script implemented
- [x] Makefile targets guarded
- [x] Migration readiness command implemented
- [x] Doctor integration updated
- [x] Tests added and passing
- [x] StateDD files updated
- [x] Committed and pushed to main
