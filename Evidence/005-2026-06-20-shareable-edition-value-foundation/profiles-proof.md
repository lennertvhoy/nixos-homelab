# Role Profile Foundation Proof

**Date:** 2026-06-20
**Slice:** BL-015 Shareable NixOS Edition Value Foundation

## Module added

`modules/profiles/default.nix` defines the following profiles:

- `minimal`
- `daily-desktop`
- `developer`
- `ai-agent-workstation`
- `trainer`
- `homelab-admin`
- `gaming-media`

## Current implementation state

| Profile | State | Packages added |
|---|---|---|
| `minimal` | Stub | none |
| `daily-desktop` | Stub (default) | none — desktop packages live in `modules/desktop` |
| `developer` | Implemented | `nil`, `shellcheck`, `tldr` |
| `ai-agent-workstation` | Stub | none |
| `trainer` | Stub | none |
| `homelab-admin` | Implemented | `nmap`, `bind`, `mtr`, `tcpdump`, `iperf3`, `sshfs`, `rclone`, `ansible`, `opentofu` |
| `gaming-media` | Stub | none — gaming packages live in `modules/gaming` |

## Host configuration

`hosts/ff-nixos-replica-vm/default.nix`:

```nix
lennertnixos.profile = "daily-desktop";
```

## Proof: profile option is enforced

The module includes an assertion that rejects unknown profiles. `nix flake check` passes, confirming the configured profile is valid and the module evaluates correctly.

## Files

- `modules/profiles/default.nix`
- `hosts/ff-nixos-replica-vm/default.nix`
- `docs/PROFILES.md`
