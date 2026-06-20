# Doctor and Hardware Scanner Proof

**Date:** 2026-06-20
**Slice:** BL-015 Shareable NixOS Edition Value Foundation

## Inside-VM doctor report

```bash
$ lennert-doctor --json
{
  "product": "Lennert's NixOS Edition",
  "overall": "BLOCKED",
  "checks": [
    {"status": "SKIP", "name": "flake health", "detail": "flake.nix not found; run inside the repo or on NixOS"},
    {"status": "OK", "name": "NixOS generation", "detail": "26.05.20260611.a037402 (Yarara)"},
    {"status": "OK", "name": "internet", "detail": "reachable https://nixos.org"},
    {"status": "OK", "name": "disk space", "detail": "/ is 28% full"},
    {"status": "OK", "name": "Podman", "detail": "podman 5.8.2"},
    {"status": "OK", "name": "Tailscale", "detail": "tailscale 1.98.2"},
    {"status": "MANUAL", "name": "GitHub auth", "detail": "gh installed but not authenticated — run 'gh auth login'"},
    {"status": "MANUAL", "name": "Flatpak/Flathub", "detail": "flatpak 1.16.6 — run 'flatpak remote-add --user flathub https://flathub.org/repo/flathub.flatpakrepo'"},
    {"status": "OK", "name": "Steam/GPU/Vulkan", "detail": "Steam present; GPU/Vulkan validation may need bare metal"},
    {"status": "OK", "name": "SSH", "detail": "sshd is active"},
    {"status": "BLOCKED", "name": "backup status", "detail": "no backup tool configured yet — see docs/BACKUP_AND_ROLLBACK.md"},
    {"status": "BLOCKED", "name": "bare-metal guard", "detail": "no approval file; make switch/install-baremetal/format-disk are refused"}
  ]
}
```

The report clearly distinguishes OK, MANUAL, BLOCKED, and SKIP states.

## Inside-VM hardware scan (partial)

```bash
$ lennert-hw-scan --json
{
  "hostname": "ff-nixos-replica-vm",
  "cpu": {
    "model": "AMD Ryzen 9 7900X3D 12-Core Processor",
    "architecture": "x86_64",
    "virtualization_extensions": "yes"
  },
  "memory": "964Mi",
  "gpu": "00:02.0 VGA compatible controller: Device 1234:1111 (rev 02)",
  "disks": "fd0:4K,sr0:1024M vda:1G",
  "network": "eth0:UP,tailscale0:UNKNOWN",
  "wifi": "not detected",
  "bluetooth": "bluetoothctl available",
  "audio": "ALSA kernel devices present",
  "webcam": "not detected",
  "displays": "unknown",
  "battery": "none detected (likely desktop)",
  "secure_boot": "mokutil not available",
  "input_devices": "\"AT Translated Set 2 keyboard\",\"QEMU QEMU USB Tablet\" ..."
}
```

The scan runs inside the VM and reports QEMU virtual hardware without exposing serial numbers or MAC addresses.

## Files

- `scripts/bin/lennert-doctor`
- `scripts/bin/lennert-hw-scan`
