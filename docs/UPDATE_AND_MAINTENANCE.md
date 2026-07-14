# Update and Maintenance Workflow

This document describes the safe, reversible workflow for updating Lennert's NixOS Edition.

## Philosophy

- **VM first:** every change is built and tested inside `ff-nixos-replica-vm` before it is considered safe.
- **Explicit lockfile updates:** `flake.lock` is only updated when you ask for it, never silently.
- **Promotion checklist:** pushing to `main` happens only after checks pass and you have reviewed the diff.
- **Rollback is always possible:** NixOS keeps previous generations, and Git keeps previous commits.

## Update commands

| Command | Purpose |
|---|---|
| `make update-lock` | Update `flake.lock` to the latest pinned inputs. Review the diff before committing. |
| `make update-check` | Run StateSpec hygiene and `nix flake check`. |
| `make update-build-vm` | Build the KVM demo VM with the current flake. |
| `make update-test-vm` | Run the automated VM boot test (`make test-vm-boot`). |
| `make update-promote` | Print the promotion checklist; does not push automatically. |

## Recommended update sequence

```bash
# 1. Review current state and create a branch if desired.
git status

# 2. Optionally update the lockfile. This is explicit and produces a diff.
make update-lock

# 3. Run hygiene and flake checks.
make update-check

# 4. Build the VM.
make update-build-vm

# 5. Boot the VM and run inside-VM checks.
make update-test-vm

# 6. Review the diff, then commit and push manually.
git diff
make update-promote   # prints the checklist
```

## What each command does

### `make update-lock`

```bash
nix flake update
```

Updates `flake.lock` to the latest revisions of `nixpkgs`, `home-manager`, `disko`, and any other inputs. This can change many packages, so the diff must be reviewed and tested before promotion.

### `make update-check`

Runs:

```bash
python3 scripts/check_state_docs.py --bootstrap-gate
nix flake check
```

If either fails, stop and fix the issue before building the VM.

### `make update-build-vm`

```bash
nixos-rebuild build-vm --flake .#ff-nixos-replica-vm
```

Builds the VM and creates a `./result` symlink. If this fails, the flake is not in a buildable state.

### `make update-test-vm`

```bash
make test-vm-boot
```

Boots the built VM, waits for SSH, runs the inside-VM command suite checks, and shuts the VM down cleanly. This is the strongest validation short of a manual graphical session.

### `make update-promote`

Prints a checklist and refuses to push automatically. It is your responsibility to review and commit, then push:

```bash
git add -A
git commit -m "feat(...): describe the change"
git push origin main
```

The printed checklist includes:

- [ ] `make update-check` passed.
- [ ] `make update-build-vm` passed.
- [ ] `make update-test-vm` passed (or manual VM boot succeeded).
- [ ] `flake.lock` diff reviewed (if `make update-lock` was used).
- [ ] StateSpec files updated if truth changed.
- [ ] Evidence captured for user-facing claims.
- [ ] Worktree is clean.

## Rollback paths

### Git rollback (bad commit)

```bash
git log --oneline -10
git revert <bad-commit>
# or
git checkout <good-commit>
```

### NixOS generation rollback (bad build)

1. Reboot.
2. Select the previous generation in the bootloader.
3. Optionally make it permanent:

```bash
sudo nixos-rebuild switch --flake .#ff-nixos-replica-vm --rollback
```

### File restore (lost personal data)

Restore from your configured restic target. See `docs/BACKUP_AND_ROLLBACK.md`.

## Bare-metal updates

Never run `nixos-rebuild switch` on bare metal until:

1. The KVM demo is accepted as a faithful preview.
2. A backup target and restore plan exist.
3. NixOS installation media is ready.
4. Lennert explicitly approves the activation.

Use `make switch` to see the guarded next steps; it will not perform the switch for you.

## Automation boundary

This workflow is intentionally human-in-the-loop. The Makefile does not:

- Automatically push to GitHub.
- Automatically switch a running NixOS host.
- Automatically format disks or install on bare metal.

Future automation (CI) may run `make update-check` on every pull request, but promotion remains a human decision.
