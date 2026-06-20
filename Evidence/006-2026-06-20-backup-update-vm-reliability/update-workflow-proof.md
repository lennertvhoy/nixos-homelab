# Update and Maintenance Workflow Proof (BL-017)

**Date:** 2026-06-20
**Status:** Makefile targets and documentation implemented; promotion remains manual

## New Makefile targets

```makefile
update-lock:
	nix flake update

update-check: check
	nix flake check

update-build-vm: build-vm

update-test-vm: test-vm-boot

update-promote:
	@echo ""
	@echo "Promotion checklist for Lennert's NixOS Edition"
	...
```

## Verification

```bash
$ make update-check
python3 scripts/check_state_docs.py --bootstrap-gate
============================================================
DOCUMENTATION HYGIENE CHECK
============================================================
📄 AGENTS.md               ✅ All checks passed
📄 STATUS.md                ✅ All checks passed
📄 PROJECT_STATE.yaml        ✅ All checks passed
📄 PROJECT_DNA.yaml          ✅ All checks passed
📄 NEXT_ACTIONS.md           ✅ All checks passed
📄 BACKLOG.md                ✅ All checks passed
📄 cross_file_rules          ✅ All checks passed
📄 bootstrap gate            ✅ All checks passed
============================================================
PASSED: All state documentation checks passed
nix flake check
warning: Git tree '/home/ff/Documents/Projects/nixos-homelab' is dirty
evaluating flake...
checking flake output 'nixosConfigurations'...
checking NixOS configuration 'nixosConfigurations.ff-nixos-replica-vm'...
checking NixOS configuration 'nixosConfigurations.ff-baremetal'...
all checks passed!

$ make update-build-vm
nix run nixpkgs#nixos-rebuild -- build-vm --flake .#ff-nixos-replica-vm
...
Done. The virtual machine can be started by running /nix/store/.../bin/run-ff-nixos-replica-vm-vm

$ make update-promote

Promotion checklist for Lennert's NixOS Edition
===============================================
Review and check off each item before pushing:

  [ ] make update-check passed
  [ ] make update-build-vm passed
  [ ] make update-test-vm passed (or manual VM boot succeeded)
  [ ] flake.lock diff reviewed (if make update-lock was used)
  [ ] StateDD files updated if truth changed
  [ ] Evidence captured for user-facing claims
  [ ] Worktree is clean

When ready, commit and push manually:

  git add -A
  git commit -m "feat(...): describe the change"
  git push origin main
```

## Documentation

- `docs/UPDATE_AND_MAINTENANCE.md` created with full workflow, rollback paths, and promotion checklist.
- `README.md` updated with a maintenance section.

## What is proven

- `make update-check` runs StateDD hygiene and `nix flake check`.
- `make update-build-vm` builds the VM.
- `make update-promote` prints the checklist and does not push automatically.
- The workflow is documented and human-in-the-loop.

## What is deliberately not claimed

- `make update-lock` was not run in this slice; lockfile remains unchanged.
- CI automation is not wired.
- Promotion is still a human decision.
