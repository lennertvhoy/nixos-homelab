# Persistent Virt-Manager Test VM Proof

**Date:** 2026-06-27
**Slice:** Persistent libvirt/virt-manager test VM (BL-020.5)
**Host:** ff-nixos-replica-vm-persistent (libvirt domain)

## What was verified

A persistent libvirt domain `ff-nixos-replica-vm-persistent` was created from the repo scripts. It boots the current NixOS flake configuration, reaches the GNOME/GDM graphical login screen, logs in to the desktop, opens a terminal, and preserves state across reboots.

## Commands used

```bash
./scripts/vm-persistent-create.sh --force
./scripts/vm-persistent-status.sh
ssh -p 2223 ff@localhost
```

Graphical interaction was performed via QEMU monitor `send-key` and `screendump` for evidence capture.

## Evidence files

- `persistent-vm-gdm.png` — GDM login screen showing user `ff` and correct current time
- `persistent-vm-desktop.png` — GNOME desktop after login, NixOS 26.05 welcome tour visible
- `persistent-vm-terminal.png` — Ghostty terminal opened with Super+Return
- `persistent-vm-reboot-gdm.png` — GDM reached again after reboot, correct time
- `persistent-vm-status.txt` — `vm-persistent-status` output
- `virsh-list-all.txt` — `virsh list --all` showing the domain
- `persistent-vm-nixos-version.txt` — `nixos-version` inside the VM
- `persistent-vm-first-run.txt` — `lennert-first-run --dry-run` inside the VM
- `persistent-vm-commands.txt` — output of `lennert-doctor`, `lennert-doctor --json`, and `lennert-first-run --dry-run`

## Key observations

- Time/date at login screen is correct (`Jun 27 14:45`, `Jun 27 14:51` after reboot). The earlier CTO-observed stale date (`Jun 20 00:09`) was not reproduced; it may have been from a boot before the host RTC was propagated.
- `timedatectl status` inside the VM reports:
  - `Local time: Sat 2026-06-27 14:40:24 CEST`
  - `System clock synchronized: no`
  - `NTP service: n/a`
  - No NTP daemon is installed in the NixOS VM image; time is set from the host RTC at boot.
- `lennert-doctor` now reports `clock/time sync` as WARN with detail: "no active NTP daemon — time is set from host RTC only".
- Reboot persistence verified: marker file `~/persistent-vm-smoke-test-marker.txt` survived reboot.

## Safety properties verified

- The create script uses the existing `ff-nixos-replica-vm` identity with a `-persistent` suffix.
- The persistent qcow2 disk is at `~/.local/share/libvirt/images/ff-nixos-replica-vm-persistent.qcow2`.
- The delete script only targets the expected domain name and disk path and requires confirmation.
- The ephemeral automated VM boot test (`make test-vm-boot`) still uses port 2222 and remains unchanged.
- The persistent VM uses port 2223 to avoid conflicts with the ephemeral test.

## Result

The persistent libvirt test VM is operational, reproducibly created from repo scripts, and manually testable in virt-manager. The remaining time-sync limitation is documented and reported by `lennert-doctor`.
