# Persistent Virt-Manager Test VM

The repository provides a **persistent libvirt test VM** so you can manually click around, test onboarding, inspect GNOME defaults, and run health checks repeatedly without rebuilding the ephemeral automated test VM.

## What it is

- Name: `ff-nixos-replica-vm-persistent`
- Same NixOS configuration as the ephemeral `ff-nixos-replica-vm`
- Persistent qcow2 disk at `~/.local/share/libvirt/images/ff-nixos-replica-vm-persistent.qcow2`
- Boots the current flake's kernel/initrd directly
- Managed by libvirt, visible in **virt-manager**
- Graphical display via SPICE
- SSH access at `ssh -p 2223 ff@localhost`

## What it is not

- It does **not** replace the automated VM boot test. `make test-vm-boot` remains the clean reproducibility gate.
- It does **not** activate bare metal. The persistent VM is still a KVM guest.
- It does **not** delete or modify unrelated libvirt domains or disks.

## Prerequisites

- libvirtd running
- User in the `libvirt` group
- `virt-manager` installed on the host (optional, for GUI)
- The flake built with `make build-vm` (the persistent scripts run this for you)

## Management commands

| Command | Purpose |
|---|---|
| `make vm-persistent-create` | Create the persistent VM from the current flake build |
| `make vm-persistent-start` | Start the VM and wait for SSH |
| `make vm-persistent-stop` | Gracefully shut down the VM |
| `make vm-persistent-rebuild` | Rebuild the VM from the current flake while preserving the disk |
| `make vm-persistent-delete` | Delete the domain and disk (asks for confirmation) |
| `make vm-persistent-status` | Show the VM state and access paths |

Try-it aliases wrap the commands above:

| Command | Purpose |
|---|---|
| `make try-vm` | Create, start, and show status of the persistent VM |
| `make try-vm-start` | Start the persistent VM and wait for SSH |
| `make try-vm-status` | Show the persistent VM state and access paths |
| `make try-vm-stop` | Gracefully shut down the persistent VM |
| `make try-vm-reset` | Stop, delete, recreate, and start the persistent VM (asks for `reset` confirmation) |

## Create and start

```bash
make vm-persistent-create
make vm-persistent-start
```

The first boot registers the NixOS closure onto the persistent disk. Subsequent boots reuse the disk, so any manual changes you make inside the VM survive.

## Open in virt-manager

The persistent VM is defined on the unprivileged `qemu:///session` connection, while virt-manager defaults to `qemu:///system`. Use the repo helper to configure the session connection and open the VM console in one step:

```bash
make vm-virt-manager
```

Alternatively, open virt-manager manually, choose **File → Add Connection**, select **QEMU/KVM user session**, and then double-click `ff-nixos-replica-vm-persistent` to open the SPICE console. Log in as user `ff` with the initial password `changeme`.

## SSH access

```bash
ssh -p 2223 ff@localhost
```

Password: `changeme`

## Manual test checklist

Run this checklist inside the persistent VM before declaring a release-ready state. Evidence screenshots and command output should be captured under `Evidence/YYYYMMDD-persistent-virt-manager-vm/`.

1. **Boot and log in**
   - Create the VM if needed: `make vm-persistent-create` (or `make try-vm` to create and start in one step)
   - Start the VM: `make vm-persistent-start` (or `make try-vm-start`)
   - Open virt-manager and double-click `ff-nixos-replica-vm-persistent`.
   - Confirm the GDM login screen appears with user `ff` and the **top-bar clock shows the current date/time**.
   - Log in as `ff` with password `changeme`.
   - Confirm the GNOME desktop loads (you may see the NixOS welcome tour; click **Skip**).

2. **Open a terminal**
   - Press **Super+Return**.
   - Confirm a Ghostty terminal window opens with the starship prompt.

3. **Run the command suite**
   - `lennert-doctor` — expect Overall `BLOCKED` (no bare-metal approval file) with OK/WARN/MANUAL/SKIP items.
   - `lennert-doctor --json` — expect valid JSON including `vm_mode: persistent-libvirt`, a `clock/time sync` check, and a `release_readiness` section.
   - `lennert-first-run --dry-run` — expect all onboarding steps printed.

4. **Check time sync**
   - Run `timedatectl status`.
   - Expected: timezone `Europe/Brussels`, local time correct.
   - Expected VM-specific status: `System clock synchronized: no`, `NTP service: n/a` (no NTP daemon is installed in the test image).
   - `lennert-doctor` will report `clock/time sync` as WARN with detail: "no active NTP daemon — time is set from host RTC only".
   - The GDM login screen should show the current date and time. An older screenshot dated `Jun 20 00:09` was stale; current boots show the correct time because the guest reads the host RTC at boot.
   - If the clock is stale by more than a few minutes, shut down the VM, verify the host clock, then start the VM again.

5. **Reboot persistence**
   - Create a marker file: `echo "test" > ~/persistent-vm-marker.txt`
   - Reboot from GNOME or run: `echo "changeme" | sudo -S reboot`
   - Wait for SSH to return: `make vm-persistent-start` or `ssh -p 2223 ff@localhost`
   - Confirm the marker file still exists: `cat ~/persistent-vm-marker.txt`
   - Confirm `date` shows the current time.

6. **Optional manual checks**
   - GNOME desktop theme, fonts, and icons look correct.
   - Tailscale daemon is running (`systemctl status tailscaled`); auth still requires `sudo tailscale up`.
   - Podman works rootlessly (`podman run --rm hello`).
   - Flatpak/Flathub setup behaves as documented.
   - Browser defaults and app grid are correct.
   - Accessibility settings (font size, contrast) are comfortable.

## Rebuilding after flake changes

```bash
make vm-persistent-rebuild
```

This rebuilds the flake VM runner, redefines the libvirt domain with the new kernel/initrd/cmdline, and keeps your persistent disk. The VM will boot into the new generation while preserving `/etc`, `/var`, `/home`, and installed packages.

## Reset the persistent VM safely

To return the VM to a clean state while keeping the same flake configuration, run:

```bash
make try-vm-reset
```

This command:

1. Stops the domain if it is running.
2. Deletes the domain and its disk at `~/.local/share/libvirt/images/ff-nixos-replica-vm-persistent.qcow2`.
3. Recreates the disk and domain from the current flake build.
4. Starts the VM and waits for SSH.

It asks you to type `reset` before deleting anything. Normal `make try-vm-stop` does **not** delete the disk.

If you prefer the underlying steps:

```bash
make vm-persistent-stop
make vm-persistent-delete   # asks for confirmation
make vm-persistent-create
make vm-persistent-start
```

## Safety notes

- `make vm-persistent-delete` asks for confirmation before deleting the disk.
- The delete script only targets the domain `ff-nixos-replica-vm-persistent` and the disk at `~/.local/share/libvirt/images/ff-nixos-replica-vm-persistent.qcow2`.
- The `--security type=none` libvirt option is used because SELinux in enforcing mode otherwise blocks QEMU from accessing `/nix/store`. The persistent VM is a local test bench, not a production server.

## Troubleshooting

**Domain creation fails with permission denied on `/nix/store`:**
Ensure the host is not blocking QEMU from accessing `/nix/store`. The create script uses `--security type=none` to disable the MAC sandbox for this VM.

**SSH on localhost:2223 is not available:**
Check the domain state with `make vm-persistent-status`. The user-mode network with port forwarding is added via qemu-commandline; if another service is using port 2223, change the port or stop the other service.

**virt-manager cannot connect:**
Make sure you are using `qemu:///session` (user session) in virt-manager, since the domain is created in the user's libvirt session.
