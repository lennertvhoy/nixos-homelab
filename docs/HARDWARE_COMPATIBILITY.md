# Hardware Compatibility

`lennert-hw-scan` evaluates whether a real machine is likely to work with Lennert's NixOS Edition before any bare-metal activation. It is non-destructive, privacy-safe, and runs on the current Fedora host as well as future NixOS hosts.

## Purpose

The scanner answers two questions:

1. Can this machine run the KVM demo? (`/dev/kvm`, CPU virtualization, RAM, libvirt)
2. What must be checked before attempting this NixOS profile on bare metal later?

It does **not** install NixOS, modify disks, or activate bare metal.

## Running the scanner

```bash
lennert-hw-scan           # human-readable report, redacted by default
lennert-hw-scan --json    # machine-readable JSON, redacted by default
lennert-hw-scan --no-redact  # include machine identifiers; prints a warning
lennert-hw-scan --help
```

By default, MAC addresses, serial numbers, UUIDs, disk IDs, WWNs, by-id paths, and the hostname are replaced with `<REDACTED:*>` tokens. Use `--no-redact` only for your own debugging and do not share that output without reviewing it first.

## Exit codes

| Exit code | Meaning |
|---|---|
| `0` | Scan completed, no major blockers. |
| `1` | Scan completed with warnings or migration risk signals. This is expected on many real machines and inside VMs. |
| `2` | Scan failed due to missing required tooling, an unsupported environment, or no meaningful report could be produced. |

Scripts and tests that call `lennert-hw-scan` must treat exit code `1` as a warning, not a failure.

## JSON schema

The JSON output includes a stable top-level schema:

```json
{
  "schema_version": "1.0.0",
  "scan_time": "2026-06-27T13:53:32+00:00",
  "hostname": "<REDACTED:hostname>",
  "redacted": true,
  "no_redact_requested": false,
  "scan_verdict": "PASS",
  "blockers": [],
  "warnings": [],
  "risk_notes": [],
  "missing_tools": [],
  "host": { "os": "...", "kernel": "...", "arch": "..." },
  "cpu": { "model": "...", "architecture": "...", "virtualization": "yes", "flags": ["vmx"] },
  "memory": { "total_human": "32 GiB", "total_bytes": 34359738368 },
  "gpu": [{ "vendor": "AMD", "model": "Navi 32", "driver_note": "amdgpu" }],
  "storage": [{ "name": "nvme0n1", "size_human": "1.8T", "type": "disk", "rotational": "0", "risk_signals": [...] }],
  "boot": { "mode": "UEFI", "secure_boot": "disabled", "tpm": "device present" },
  "network": [{ "type": "wifi", "name": "wlp0s20f3", "state": "UP" }],
  "audio": { "status": "pipewire/pulseaudio (pactl available)", "devices": [...] },
  "display": { "status": "wayland-info available (wayland)", "session_type": "wayland", "devices": [...] },
  "power": { "battery_present": true, "batteries": [...] },
  "virtualization_readiness": { "kvm": "/dev/kvm present", "libvirt": "virsh qemu:///session reachable", "nested_virt_note": "..." },
  "nix": { "available": true, "version": "2.34.7" }
}
```

`schema_version` is the automation contract. Future versions will bump it if fields change semantics or are removed.

## Migration risk classification

The scanner classifies findings into three buckets:

- **Blockers** — likely prevent a safe bare-metal attempt.
  - CPU lacks hardware virtualization (when the KVM demo is required).
  - Boot mode is BIOS (this profile uses systemd-boot, which requires UEFI).
  - No storage devices detected at all.

- **Warnings** — need attention before migration.
  - Secure Boot is enabled.
  - NVIDIA GPU detected (proprietary driver configuration).
  - Possible LUKS/LVM or other encryption present.
  - Less than 8 GiB RAM.
  - `/dev/kvm` missing (KVM demo will be slow or unavailable).
  - libvirt/virsh missing (cannot run the persistent VM demo).
  - Nix is not installed.
  - Optional scanner tools are missing.

- **Risk notes** — informational hints.
  - AMD/Intel GPU detected (mesa drivers usually work).
  - Wi-Fi or Bluetooth detected (firmware may be needed).
  - Laptop battery detected (review power management).

## VM-limited output

Inside the KVM demo VM, some checks are intentionally limited:

- GPU model may be "QEMU" or missing.
- Battery is usually not present.
- Network devices are virtual.
- Display info depends on SPICE/QEMU graphics.

This is expected. Use the scanner on the host for the authoritative pre-migration report.

## Privacy and security

- The default scan does not use `dmidecode` or other privileged serial-heavy commands.
- No data is uploaded.
- Identifiers are redacted before any output is printed.
- `--no-redact` requires an explicit flag and adds a visible warning.

## Troubleshooting

### Scanner reports missing optional tools

Install the relevant packages for your distro:

- `pciutils` — `lspci`
- `usbutils` — `lsusb`
- `util-linux` — `lsblk`, `free`
- `iproute2` — `ip`
- `mokutil` — Secure Boot status

On NixOS, these are installed declaratively by `modules/lennert-cli/default.nix`.

### Scanner exits 2 on unsupported platform

`lennert-hw-scan` only supports Linux. On macOS or Windows it exits `2`.

### `--no-redact` still shows some identifiers

The redaction patterns cover common machine identifiers but may miss unusual formats. Review `--no-redact` output before sharing it, and report patterns that should be redacted.

## Integration with `lennert-doctor`

When `lennert-doctor` runs on a host or unknown-VM mode, it calls `lennert-hw-scan --json` with a 15-second timeout and summarizes the verdict as a `hardware compatibility` check. Doctor remains best-effort: if the scanner is missing, times out, or returns warnings, doctor reports `SKIP` or `WARN` rather than failing.
