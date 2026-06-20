# Build Summary: Shareable NixOS Edition Reframe

**Date:** 2026-06-20

## Commands run

```bash
python3 scripts/check_state_docs.py --bootstrap-gate
. /home/ff/.nix-profile/etc/profile.d/nix.sh
nix flake check
nix run nixpkgs#nixos-rebuild -- build-vm --flake .#ff-nixos-replica-vm
```

## Results

| Command | Result |
| --- | --- |
| `check_state_docs.py --bootstrap-gate` | PASSED |
| `nix flake check` | PASSED (with dirty-worktree warning) |
| `nixos-rebuild build-vm --flake .#ff-nixos-replica-vm` | PASSED |

## VM runner

```
/nix/store/rhag75zsikv0g73b97gas3996r2vm43i-nixos-vm/bin/run-ff-nixos-replica-vm-vm
```

The `./result` symlink points to the new VM runner.

## Notes

- Build was fast because the system configuration was already cached from the BL-007 to BL-012 sprint; only the docs/state-file changes were new.
- The dirty-worktree warning from `nix flake check` is expected because this session's new evidence and state files are not yet committed.
- No bare-metal activation was performed.
