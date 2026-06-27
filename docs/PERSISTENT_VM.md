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

## Create and start

```bash
make vm-persistent-create
make vm-persistent-start
```

The first boot registers the NixOS closure onto the persistent disk. Subsequent boots reuse the disk, so any manual changes you make inside the VM survive.

## Open in virt-manager

```bash
virt-manager
```

You will see `ff-nixos-replica-vm-persistent` in the VM list. Double-click it to open the SPICE console. Log in as user `ff` with the initial password `changeme`.

## SSH access

```bash
ssh -p 2223 ff@localhost
```

Password: `changeme`

## Manual test checklist

Use this VM to verify things that are hard to test automatically:

- GNOME desktop theme, fonts, and icons look correct
- `lennert-first-run --dry-run` prints all onboarding steps
- `lennert-doctor` reports the expected health state
- Tailscale daemon is running (auth still requires `sudo tailscale up`)
- Podman works rootlessly
- Flatpak/Flathub setup behaves as documented
- Browser defaults and app grid are correct
- Accessibility settings (font size, contrast) are comfortable

## Rebuilding after flake changes

```bash
make vm-persistent-rebuild
```

This rebuilds the flake VM runner, redefines the libvirt domain with the new kernel/initrd/cmdline, and keeps your persistent disk. The VM will boot into the new generation while preserving `/etc`, `/var`, `/home`, and installed packages.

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
