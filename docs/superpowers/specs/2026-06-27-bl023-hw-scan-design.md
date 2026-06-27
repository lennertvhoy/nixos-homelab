# BL-023 Hardware Compatibility Scanner Hardening — Design

**Approved:** 2026-06-27  
**Scope:** Harden `lennert-hw-scan` so it evaluates whether a real machine is safe or risky for the NixOS profile before any bare-metal activation.  
**Constraint:** No bare-metal activation. No weakening of VM tests. Privacy-safe by default.

## Goal

Make bare-metal migration harder to do accidentally and easier to evaluate safely. The scanner answers: *“Can I safely attempt this NixOS profile on this machine later, and what must I check first?”*

## Decision

Rewrite `scripts/bin/lennert-hw-scan` as a single self-contained Python 3 script using only the stdlib. This gives stable JSON, testable redaction, and clean exit codes without splitting logic across languages.

## CLI

```bash
lennert-hw-scan           # human-readable report, redacted
lennert-hw-scan --json    # machine-readable JSON, redacted
lennert-hw-scan --no-redact  # include identifiers; prints/sets a warning flag
lennert-hw-scan --help
```

## Exit codes

- `0` — scan completed, no major blockers.
- `1` — scan completed with warnings or migration risk signals.
- `2` — scan failed due to missing required tooling or unsupported environment.

## JSON schema contract

Top-level fields (stable):

```json
{
  "schema_version": "1.0.0",
  "scan_time": "2026-06-27T13:53:32Z",
  "hostname_redacted": "<REDACTED:hostname>",
  "redacted": true,
  "no_redact_requested": false,
  "scan_verdict": "PASS|WARN|BLOCKED",
  "blockers": [],
  "warnings": [],
  "risk_notes": [],
  "missing_tools": [],
  "host": { "os", "kernel", "arch" },
  "cpu": { "model", "architecture", "virtualization", "flags" },
  "memory": { "total_human", "total_bytes" },
  "gpu": [{ "vendor", "model", "driver_note" }],
  "storage": [{ "name", "size_human", "type", "risk_signals" }],
  "boot": { "mode", "secure_boot", "tpm" },
  "network": [{ "type", "name_redacted", "mac_redacted" }],
  "audio": { "status", "devices" },
  "display": { "status", "devices" },
  "power": { "battery_present", "batteries" },
  "virtualization_readiness": { "kvm", "libvirt", "nested_virt_note" },
  "nix": { "available", "version" }
}
```

`schema_version` is included so future automation can handle field additions.

## Redaction

By default, replace:

- MAC addresses → `<REDACTED:mac>`
- Serial numbers → `<REDACTED:serial>`
- UUIDs → `<REDACTED:uuid>`
- Disk IDs/WWNs/by-id paths → `<REDACTED:disk-id>`
- Hostname → `<REDACTED:hostname>`
- Other machine-identifying strings (e.g., DMI serial fields) → `<REDACTED:identifier>`

`--no-redact` disables redaction and sets `no_redact_requested: true` plus a warning in text mode.

## Tooling philosophy

- Use non-root, commonly available commands: `/proc/cpuinfo`, `lscpu`, `lspci`, `lsblk`, `ip`, `pactl`/`aplay`, `/sys/class/power_supply`, `/sys/firmware/efi`, `mokutil` (Secure Boot, optional), `systemd-detect-virt`, `virsh`, `nix`.
- Avoid `dmidecode` and other privileged serial-heavy commands by default.
- Missing optional tools are recorded in `missing_tools` and usually produce WARN, not FAIL.
- Exit code 2 is used only when the scan cannot produce a meaningful report.

## Migration risk classification

The scanner classifies findings as:

- **Blockers** — likely prevent a safe bare-metal attempt (e.g., no UEFI on a UEFI-only profile, CPU lacks virtualization when KVM demo is required).
- **Warnings** — need attention before migration (e.g., Secure Boot enabled, NVIDIA GPU, encrypted disk present, missing Nix).
- **Risk notes** — informational migration hints (e.g., Wi-Fi chipset may need firmware, laptop power profiles).

## Doctor integration

`lennert-doctor` calls `lennert-hw-scan --json` only when meaningful (host/VM-other mode), with a timeout. Failure to run or parse the scanner is `SKIP`/`WARN`, never `BLOCKED`. The doctor adds:

- A `hardware compatibility` check summarizing the scanner verdict.
- Any scanner blockers/warnings to `release_readiness` only if they affect the host's ability to run the KVM demo or safely attempt bare metal later.

## Tests

- `scripts/test_hw_scan.py` — pytest-compatible unit tests for parsers and redaction using `fixtures/hw_scan_fake/`.
- `scripts/test-vm-smoke.sh` — validates `--help`, text output, and JSON output/schema; explicitly accepts exit code 1 as a warning, not a failure.

## Evidence

Capture under `Evidence/011-2026-06-27-bl023-hardware-compatibility-scanner/`:

- Baseline validation summary
- Redacted text scan
- Redacted JSON scan
- Redaction proof
- Doctor integration proof (if added)
- Final validation logs

## Docs

- New `docs/HARDWARE_COMPATIBILITY.md`
- Updated `docs/COMMANDS.md`
- Updated `docs/RELEASE.md`
- Updated `docs/TROUBLESHOOTING.md`

## NixOS packaging

Add `python3` to `modules/lennert-cli/default.nix` `environment.systemPackages` so the script works inside the NixOS VM from declarative packages.

## Validation

- `make test-fast`
- `make test-vm-boot`
- `nix flake check --no-build`
- `python3 scripts/check_state_docs.py --bootstrap-gate`
- `lennert-hw-scan` on host
- `lennert-hw-scan --json` on host
- Scanner inside persistent VM if feasible
