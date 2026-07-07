# Command Suite Proof

**Date:** 2026-06-20
**Slice:** BL-015 Shareable NixOS Edition Value Foundation

## Commands implemented

- `lennert-system-about`
- `lennert-doctor`
- `lennert-hw-scan`
- `lennert-first-run`

All scripts live in `scripts/bin/`, are executable, use `set -euo pipefail`, and support `--help`. The first three also support `--json`.

## Host-side proof

### lennert-system-about --help

```text
Usage: lennert-system-about [OPTIONS]

Print a readable summary of this NixOS Edition system.

Options:
  --help    Show this help message.
  --json    Output machine-readable JSON (basic fields only).

Examples:
  lennert-system-about
  lennert-system-about --json
```

### lennert-system-about --json (host)

```json
{
  "product": "<product-name>",
  "nixos_version": "unknown",
  "hostname": "<hostname>",
  "flake_host": "unknown",
  "enabled_profile": "unknown",
  "installed_modules": ["desktop","devtools","containers","remote","gaming","virtualization","lennert-cli"],
  "baremetal_status": "BLOCKED",
  "docs_portal": "http://127.0.0.1:8088",
  "repo_url": "<repo-url>"
}
```

### lennert-doctor --json (host)

```json
{
  "product": "<product-name>",
  "overall": "BLOCKED",
  "checks": [
    {"status": "SKIP", "name": "flake health", "detail": "nix command not available"},
    {"status": "SKIP", "name": "NixOS generation", "detail": "nixos-version not available (not NixOS or not in PATH)"},
    {"status": "OK", "name": "internet", "detail": "reachable https://nixos.org"},
    {"status": "OK", "name": "disk space", "detail": "/ is 64% full"},
    {"status": "OK", "name": "Podman", "detail": "podman 5.8.2"},
    {"status": "OK", "name": "Tailscale", "detail": "tailscale 1.98.4"},
    {"status": "OK", "name": "GitHub auth", "detail": "gh auth status succeeded"},
    {"status": "OK", "name": "Flatpak/Flathub", "detail": "flatpak 1.18.0, flathub remote present"},
    {"status": "OK", "name": "Steam/GPU/Vulkan", "detail": "Steam present; GPU/Vulkan validation may need bare metal"},
    {"status": "OK", "name": "SSH", "detail": "sshd is active"},
    {"status": "BLOCKED", "name": "backup status", "detail": "no backup tool configured yet — see docs/BACKUP_AND_ROLLBACK.md"},
    {"status": "BLOCKED", "name": "bare-metal guard", "detail": "no approval file; make switch/install-baremetal/format-disk are refused"}
  ]
}
```

### lennert-hw-scan --json (host, partial)

```json
{
  "hostname": "<hostname>",
  "cpu": <redacted>,
  "memory": "<redacted>",
  "gpu": "<redacted>",
  "disks": "<redacted>",
  "network": "<redacted>",
  "wifi": "<redacted>",
  "bluetooth": "<redacted>",
  "audio": "<redacted>",
  "webcam": "<redacted>",
  "displays": "<redacted>",
  "battery": "<redacted>",
  "secure_boot": "<redacted>",
  "input_devices": "<redacted>"
}
```

### lennert-first-run --dry-run (host, partial)

```text
<product-name> — First-Run Wizard
==========================================
Mode: DRY-RUN (no changes)

This wizard helps you complete the setup that cannot be done declaratively:
authentication, SSH keys, browser profiles, and personal preferences.
No secrets are stored in the repository.

--- Timezone, keyboard, and language ---
Current timezone: <timezone>
Check with: timedatectl
Current keyboard layout: unknown
Check with: localectl
Current locale: <locale>
Verify these match your location (default is Europe/Brussels + Belgian keyboard).

--- Git identity ---
Current user.name:  <git-user-name>
Current user.email: <git-user-email>

Step: Set Git user.name
[dry-run] would prompt to run: git config --global user.name 'Your Name'
```

## Interpretation

- All four commands exist, are executable, and produce useful output.
- `--json` output from `system-about`, `doctor`, and `hw-scan` is valid JSON.
- `--dry-run` for `first-run` prints steps without making changes.
- On the non-NixOS Fedora host, NixOS-specific checks gracefully report SKIP.

## Files

- `scripts/bin/lennert-system-about`
- `scripts/bin/lennert-doctor`
- `scripts/bin/lennert-hw-scan`
- `scripts/bin/lennert-first-run`
- `modules/lennert-cli/default.nix`
