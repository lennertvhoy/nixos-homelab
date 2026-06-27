# Installation Safety Policy

This repository is designed to be safe to clone, build, and run in a KVM virtual machine. Dangerous actions that could install NixOS on bare metal or destroy disks are blocked by default.

## Safety levels

| Level | Meaning | Examples |
|---|---|---|
| `SAFE_VM` | Build or run the KVM demo VM only. | `make build-vm`, `make run-vm`, `make try-vm`, `make test-vm-boot` |
| `SAFE_INSPECT` | Inspect the host without changing it. | `lennert-doctor`, `lennert-hw-scan`, `make vm-persistent-status`, `make safety-check`, `lennert-migration-readiness` |
| `DRY_RUN_ONLY` | Build or evaluate without switching. | `nix flake check`, `make build-host-dry-run`, `make eval-host`, `make update-check` |
| `HOST_SWITCH_GUARDED` | `nixos-rebuild switch`/`test` on a host is refused unless approved. | `make switch`, `make switch-host` |
| `DISK_DESTRUCTIVE_BLOCKED` | Partitioning, formatting, or installing is refused unless explicitly approved. | `make install`, `make install-baremetal`, `make format-disk` |

## Blocked commands

The following commands are refused by default:

- `make switch`
- `make switch-host`
- `make install`
- `make install-baremetal`
- `make format-disk`

None of these targets perform destructive actions, even when an approval file exists. They only print the manual next steps.

## Why bare-metal activation is blocked by default

Activating this NixOS configuration on physical hardware means partitioning disks, installing a bootloader, and potentially overwriting data. The `ff-baremetal` host is a placeholder. We validate the configuration in KVM first.

## Approval requirements

Before any future bare-metal attempt, the operator must have:

1. A verified backup target and a successful restore drill.
2. A hardware compatibility scan with no unaccepted blockers.
3. NixOS installation media ready.
4. Explicit human approval from the system owner.

## Approval files

Approval files live in `.local-approvals/` (gitignored). Each file is scoped to a specific action and host. See `docs/assets/approval-template.yaml.example` for the format.

An approval file must contain:

- `action`: the guarded action name
- `host`: the target hostname
- `disk`: the target disk label, if the action is disk-destructive
- `created`: ISO 8601 timestamp
- `expires`: ISO 8601 timestamp, or `no_expiry: true`
- `confirmation_phrase`: a human-typed phrase
- `reason`: human-readable justification

Approval expires by default. Use short expiry (for example, one hour) for exploratory work. `no_expiry` requires an explicit field and is strongly discouraged.

## What must never be automated

The following actions must never be run by an automated script, CI job, or AI agent without explicit human approval captured outside the repo:

- Running `nixos-rebuild switch` on bare metal.
- Running `nixos-install` on bare metal.
- Partitioning or formatting any disk.
- Writing a bootloader to a physical disk.
- Destroying the persistent VM disk intentionally without confirmation.

## Safe alternatives

- Try the system safely: `make build-vm && make try-vm`
- Inspect the host: `lennert-doctor` and `lennert-hw-scan`
- Check migration readiness: `lennert-migration-readiness`
- Rehearse backup/restore: `lennert-backup-demo`
