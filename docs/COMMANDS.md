# Command Suite

The NixOS Edition provides a small command suite to make the system easier to inspect, verify, and set up.

## Commands

### `lennert-system-about`

Print a readable summary of the system: product name, NixOS version, flake host, enabled profile, installed modules, useful commands, docs portal link, backup/update/test commands, and bare-metal guard status.

```bash
lennert-system-about
lennert-system-about --json
lennert-system-about --help
```

### `lennert-doctor`

Run a non-destructive health check. Reports OK / WARN / MANUAL / BLOCKED / SKIP for each area.

```bash
lennert-doctor
lennert-doctor --json
lennert-doctor --help
```

JSON output includes `vm_mode`, which distinguishes:

- `bare-metal` — running on physical hardware
- `persistent-libvirt` — the persistent `ff-nixos-replica-vm-persistent` libvirt/virt-manager VM
- `ephemeral-build-vm` — the ephemeral `make test-vm-boot` / `make run-vm*` runner
- `vm-other` — another virtualized environment

Checks include:

- flake health
- NixOS generation
- host identity (`ff-nixos-replica-vm`)
- VM mode detection
- internet reachability
- disk space
- clock / time sync (timezone, current time, NTP daemon status)
- required commands available (git, gh, podman, flatpak, tailscale, ssh, sshd)
- container stack readiness (Podman rootless)
- VM / KVM / virtualization readiness (`/dev/kvm`, nested virt)
- Tailscale installed and authentication state
- GitHub CLI auth
- Flatpak / Flathub remote
- Steam / GPU / Vulkan baseline
- SSH daemon
- first-run / onboarding status (Git identity, SSH key, gh auth, Tailscale, Flathub)
- backup status
- update workflow availability
- automated VM boot test availability
- persistent libvirt VM availability
- safety guardrails (bare-metal approval file)
- StateSpec file consistency

#### Release readiness section

`lennert-doctor` now reports a `release_readiness` verdict:

| Verdict | Meaning |
|---|---|
| `PASS` | No blockers and no warnings. The repo meets the documented release-ready criteria. |
| `WARN` | No blockers, but one or more warnings exist (for example, no real backup target, clock/time sync WARN, or persistent VM not yet created). |
| `BLOCKED` | One or more blockers exist (for example, `nix flake check --no-build` failed, StateSpec files missing, libvirt/KVM host not ready, or required commands missing). |
| `SKIP` | The repo root could not be found, so the assessment could not run. Common inside the VM or on a non-NixOS host without the repository. |

Text output prints the verdict plus a list of `Blockers:` and `Warnings:`. JSON output includes:

```json
{
  "release_readiness": {
    "verdict": "WARN",
    "blockers": [],
    "warnings": [
      "no real backup target configured",
      "clock/time sync not verified or NTP unavailable"
    ]
  }
}
```

On the host with the repository at `/home/ff/Documents/Projects/nixos-homelab`, expect `release_readiness` to be `PASS` when the flake, StateSpec files, libvirt/KVM host readiness, and VM boot test are all healthy. It becomes `WARN` when warnings such as "no real backup target configured" or "clock/time sync not verified" are active. It is `BLOCKED` if any blocker is present.

Inside the persistent VM, `release_readiness` is `SKIP` because the repository root is not present; this is expected and not a bug.

### `lennert-migration-readiness`

Report whether this machine is ready for a real NixOS migration attempt. Combines doctor release readiness, hardware scan verdict, backup target state, persistent VM status, and bare-metal approval state.

```bash
lennert-migration-readiness
lennert-migration-readiness --json
lennert-migration-readiness --help
```

Exit codes:

- `0` — `PASS`: no blockers and no warnings.
- `1` — `WARN`: no blockers, but warnings exist.
- `2` — `BLOCKED`: one or more blockers prevent migration.

JSON output includes:

- `verdict`
- `approval_state`
- `release_readiness`
- `hardware_scan`
- `backup_target`
- `persistent_vm_state`
- `blockers`
- `warnings`
- `required_actions`
- `hardware_blockers`
- `hardware_warnings`

### `lennert-hw-scan`

Collect non-secret hardware facts and classify migration risk for the NixOS profile. Stays local; no uploads. Redacts MAC addresses, serial numbers, UUIDs, disk IDs, WWNs, by-id paths, and the hostname by default.

```bash
lennert-hw-scan              # human-readable report, redacted
lennert-hw-scan --json       # machine-readable JSON, redacted
lennert-hw-scan --no-redact  # include identifiers; prints a warning
lennert-hw-scan --help
```

Exit codes:

- `0` — scan completed, no major blockers.
- `1` — scan completed with warnings or migration risk signals (expected on many real machines).
- `2` — scan failed due to missing required tooling or unsupported environment.

Reports:

- CPU model/family, architecture, and virtualization support
- RAM
- GPU vendor/model and driver implications
- storage devices, sizes, types, and encryption/partitioning risk signals
- boot mode (UEFI/BIOS), Secure Boot status, TPM presence
- network devices (Ethernet/Wi-Fi/Bluetooth), redacted
- audio devices
- display/session-relevant hardware
- laptop battery/power profile signals
- kernel version and host OS
- KVM/libvirt readiness
- Nix availability/version
- missing tool diagnostics
- migration risk verdict (`PASS`/`WARN`/`BLOCKED`) with blockers, warnings, and risk notes

See [docs/HARDWARE_COMPATIBILITY.md](HARDWARE_COMPATIBILITY.md) for the JSON schema, risk classification, and privacy notes.

### `lennert-first-run`

Guided first-run setup wizard. Non-destructive; use `--dry-run` to preview.

```bash
lennert-first-run --dry-run
lennert-first-run
lennert-first-run --help
```

Guides you through:

- timezone / keyboard / language checks
- Git name and email
- GitHub CLI authentication
- Tailscale authentication
- Flathub remote setup
- SSH key generation
- browser profile notes
- AI CLI authentication notes
- backup setup, update workflow, and docs portal pointers

No secrets are stored in the repository.

### `lennert-backup-status`

Honest status report for backup tooling and real backup targets. Does not access personal data or run a backup.

```bash
lennert-backup-status
lennert-backup-status --json
lennert-backup-status --help
```

### `lennert-backup-demo`

Non-destructive backup/restore rehearsal using restic. Creates a temporary sample directory and repository in `/tmp`, backs up, restores, compares, and cleans up.

```bash
lennert-backup-demo
lennert-backup-demo --json
lennert-backup-demo --help
```

## Try-it make targets (persistent libvirt VM)

| Command | Purpose |
|---|---|
| `make try-vm` | Create, start, and show status of the persistent VM |
| `make try-vm-start` | Start the persistent VM and wait for SSH |
| `make try-vm-status` | Show the persistent VM state and access paths |
| `make try-vm-stop` | Gracefully shut down the persistent VM |
| `make try-vm-reset` | Stop, delete, recreate, and start the persistent VM (asks for `reset` confirmation) |

`make try-vm` is equivalent to running `make build-vm`, `make vm-persistent-create`, `make vm-persistent-start`, and `make vm-persistent-status` in sequence. See [docs/TRY_IT_IN_KVM.md](docs/TRY_IT_IN_KVM.md) and [docs/PERSISTENT_VM.md](docs/PERSISTENT_VM.md) for details.

## Update workflow commands

| Command | Purpose |
|---|---|
| `make update-lock` | Update `flake.lock` (review diff before committing) |
| `make update-check` | Run StateSpec hygiene and `nix flake check` |
| `make update-build-vm` | Build the KVM demo VM |
| `make update-test-vm` | Boot the VM and run inside-VM checks |
| `make update-promote` | Print the promotion checklist; does not push |

## Inspect / dry-run commands

| Command | Purpose |
|---|---|
| `make safety-check` | Run the safety guard policy check |
| `make migration-readiness` | Report migration readiness (text) |
| `make build-host-dry-run` | Dry-run build for the current host |
| `make eval-host` | Evaluate the flake for the current host |

## Test commands

| Command | Purpose |
|---|---|
| `make test-vm-smoke` | Fast host-side smoke tests |
| `make test-fast` | Alias for `make test-vm-smoke` |
| `make test-vm-boot` | Automated VM boot test |
| `make test-all` | Run fast tests and VM boot test |

## Installation

The core commands are installed by the `modules/lennert-cli/default.nix` NixOS module. Backup helpers are installed by `modules/backup/default.nix`. The KVM demo host `ff-nixos-replica-vm` enables both by default.

## Safety

- None of these commands modify disks, install NixOS, or activate bare metal.
- `lennert-first-run` only runs the commands you confirm; `--dry-run` prints steps without executing.
- `lennert-hw-scan` does not include serial numbers or MAC addresses.
- `lennert-backup-demo` only touches files under `/tmp` and cleans up automatically.
