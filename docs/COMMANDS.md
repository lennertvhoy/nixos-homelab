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
- StateDD file consistency

### `lennert-hw-scan`

Collect non-secret hardware facts. Stays local; no uploads.

```bash
lennert-hw-scan
lennert-hw-scan --json
lennert-hw-scan --help
```

Reports:

- CPU model, architecture, and virtualization support
- memory
- GPU
- disks
- network interfaces and Wi-Fi
- Bluetooth
- audio
- webcam
- displays
- battery / laptop state
- secure boot state
- input devices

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

## Update workflow commands

| Command | Purpose |
|---|---|
| `make update-lock` | Update `flake.lock` (review diff before committing) |
| `make update-check` | Run StateDD hygiene and `nix flake check` |
| `make update-build-vm` | Build the KVM demo VM |
| `make update-test-vm` | Boot the VM and run inside-VM checks |
| `make update-promote` | Print the promotion checklist; does not push |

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
