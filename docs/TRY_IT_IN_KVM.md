# Try It in KVM

This guide shows a technical user how to build and run the NixOS Edition in a KVM virtual machine on their own machine.

## Prerequisites

- A Linux host with KVM enabled (`/dev/kvm` exists and your user can access it).
- The Nix package manager installed with flakes enabled:

  ```bash
  nix --version
  cat ~/.config/nix/nix.conf | grep experimental-features
  ```

  If flakes are not enabled, add to `~/.config/nix/nix.conf`:

  ```
  experimental-features = nix-command flakes
  ```

- At least 8 GB RAM and ~30 GB free disk space for the VM image.

## Quick start

```bash
git clone https://github.com/lennertvhoy/nixos-homelab.git
cd nixos-homelab
make build-vm
make run-vm
```

Then connect with a VNC client to `localhost:5901` and log in as user `ff` with initial password `changeme`.

## Step-by-step

### 1. Build the VM

```bash
nixos-rebuild build-vm --flake .#ff-nixos-replica-vm
```

This creates a `./result` symlink with the VM runner script.

### 2. Run the VM with desktop mode

```bash
./scripts/run-vm-desktop.sh
```

Forwarded services:

- VNC display on `localhost:5901`
- SSH on `localhost:2222`

### 3. Run nested-virtualization mode

If you want to prove nested KVM inside the guest:

```bash
./scripts/run-vm-nested.sh
```

Inside the VM:

```bash
ls -la /dev/kvm
virsh --version
qemu-system-x86_64 --version
```

### 4. Connect via SSH

```bash
ssh -p 2222 ff@localhost
```

The initial password is `changeme`. Change it after first login if you keep the VM around.

## What to check inside the VM

```bash
nixos-version
podman --version
docker --version   # alias to podman
tailscale --version
flatpak --version
steam --version    # may print version to stderr
node --version
python3 --version
rustc --version
```

## Stopping the VM

From inside the VM:

```bash
poweroff
```

Or from the QEMU monitor (if you started with a monitor socket):

```bash
socat - UNIX-CONNECT:/tmp/vm-monitor-nested.sock
(qemu) system_powerdown
```

## Troubleshooting

- **Build fails with disk-space errors:** the VM image is created in the Nix store; ensure `/nix` has enough space or configure a separate Nix store volume.
- **SSH connection refused:** wait for GDM to appear first; the SSH service starts during boot.
- **VNC shows a black screen:** the VM may still be booting; give it 30–60 seconds.
- **Nested virt not working:** make sure the replica VM was launched with `./scripts/run-vm-nested.sh` and your physical host has nested KVM enabled in BIOS/kernel.
