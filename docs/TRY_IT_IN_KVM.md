# Try it in KVM

This guide walks you through cloning the repository, building the NixOS demo VM, and running it as a persistent libvirt guest on your own Linux host. No bare-metal activation, private credentials, or NixOS installation media are required.

- Repository: `https://github.com/lennertvhoy/nixos-homelab`
- Local clone path used in examples: `/home/ff/Documents/Projects/nixos-homelab`
- Demo host: `ff-nixos-replica-vm`
- Persistent VM name: `ff-nixos-replica-vm-persistent`
- Persistent disk: `~/.local/share/libvirt/images/ff-nixos-replica-vm-persistent.qcow2`

---

## 1. Host prerequisites

You need a Linux host with:

- **Nix** installed with flakes enabled (`nix --version` should report 2.34 or newer).
- **libvirtd** running and your user in the `libvirt` group.
- **KVM** support available (`/dev/kvm` exists and your user can access it).
- **virt-manager** installed if you want a graphical console (optional but recommended).
- At least **~30 GB free disk space** for the Nix store, VM runner, and persistent qcow2 disk.
- At least **~8 GB RAM** for the host plus the VM (the VM is configured with several GB).
- Internet access for the initial flake evaluation and package fetch.

Verify the basics:

```bash
nix --version
systemctl is-active libvirtd
groups | grep libvirt
ls -la /dev/kvm
virt-manager --version
```

If `libvirtd` is not running, start and enable it. If your user is not in the `libvirt` group, add it, log out, and log back in.

---

## 2. Clone the repository

```bash
git clone https://github.com/lennertvhoy/nixos-homelab.git /home/ff/Documents/Projects/nixos-homelab
cd /home/ff/Documents/Projects/nixos-homelab
```

All later commands assume you are in `/home/ff/Documents/Projects/nixos-homelab`.

---

## 3. Fast validation

Run the host-side smoke tests before building the VM:

```bash
make test-fast
```

This runs `scripts/test-vm-smoke.sh`, which checks that the repo structure, StateSpec files, and basic tooling are in place. It does not boot the VM.

---

## 4. Build the VM

```bash
make build-vm
```

This is equivalent to:

```bash
nixos-rebuild build-vm --flake .#ff-nixos-replica-vm
```

The first build downloads a NixOS closure and produces `./result/bin/run-ff-nixos-replica-vm-vm`. Depending on cache warmth and bandwidth, this can take from a few minutes to over an hour. Subsequent builds are incremental.

The build only touches files inside the repo and the Nix store. It does not create libvirt domains or disks yet.

---

## 5. Create and start the persistent VM

The recommended way to explore the system is the persistent libvirt VM:

```bash
make try-vm
```

`make try-vm` runs:

1. `make build-vm`
2. `make vm-persistent-create` — defines the libvirt domain and allocates the qcow2 disk
3. `make vm-persistent-start` — starts the VM and waits for SSH on port `2223`
4. `make vm-persistent-status` — prints access paths and current state

The first boot registers the NixOS closure onto the persistent disk. Subsequent boots reuse the disk, so changes you make inside `/home/ff`, `/etc`, and `/var` survive reboots.

---

## 6. Start, stop, status, and reset

After the VM is created, you can manage it with the `try-vm-*` aliases:

| Command | Purpose |
|---|---|
| `make try-vm-start` | Start the VM and wait for SSH on `localhost:2223` |
| `make try-vm-status` | Show domain state, SSH port, and SPICE display URI |
| `make try-vm-stop` | Gracefully shut down the VM |
| `make try-vm-reset` | Stop, delete, recreate, and start the VM (asks for `reset` confirmation) |

`make try-vm-stop` does **not** delete the disk. `make try-vm-reset` removes the disk at `~/.local/share/libvirt/images/ff-nixos-replica-vm-persistent.qcow2` and rebuilds it from the current flake, so save any data you want to keep before resetting.

If you prefer the underlying commands:

```bash
make vm-persistent-stop
make vm-persistent-delete   # interactive confirmation
make vm-persistent-create
make vm-persistent-start
```

---

## 7. Open the VM in virt-manager

```bash
virt-manager
```

Make sure virt-manager is using `qemu:///session` (user session), because the domain is created in your user's libvirt session. You will see `ff-nixos-replica-vm-persistent` in the VM list. Double-click it to open the SPICE console.

Log in as user `ff` with the initial password `changeme`.

---

## 8. SSH and SPICE access

From the host:

```bash
ssh -p 2223 ff@localhost
```

Password: `changeme`

The SPICE display is available at:

```
spice://127.0.0.1:5900
```

You can open this directly from virt-manager or from a SPICE client such as `remote-viewer`:

```bash
remote-viewer spice://127.0.0.1:5900
```

---

## 9. Run the command suite

Inside the persistent VM (or on the host with the repo available), run:

```bash
lennert-doctor
```

Expect:

- Overall status `BLOCKED` because the bare-metal approval file is absent by design.
- A mix of `OK`, `WARN`, `MANUAL`, and `SKIP` checks.
- `vm_mode: persistent-libvirt`.
- `clock/time sync` reported as `WARN` because the test VM has no NTP daemon; time is set from the host RTC at boot.

For machine-readable output:

```bash
lennert-doctor --json
```

The JSON includes a top-level `release_readiness` object. Inside the VM it is `SKIP` because the repository root is not mounted there:

```json
{
  "verdict": "SKIP",
  "blockers": ["repo root not found; run inside the project"],
  "warnings": []
}
```

On the host with the repository, when the flake, StateSpec files, and libvirt/KVM host readiness are all healthy, the verdict is `PASS`. It becomes `WARN` if warnings such as "no real backup target configured" or "clock/time sync not verified" are active.

Preview the first-run wizard without making changes:

```bash
lennert-first-run --dry-run
```

---

## 10. What you may safely test

These actions are safe inside the persistent VM:

- Log in, open the GNOME desktop, and change GNOME settings.
- Open a terminal (`Super+Return`) and run the `lennert-*` commands.
- Run `podman run --rm hello` to verify rootless containers.
- Run `lennert-backup-demo` to rehearse a local backup/restore cycle.
- Create files in `/home/ff` and reboot to confirm persistence.
- Run `make vm-persistent-rebuild` on the host to apply flake changes while keeping the disk.
- Run `make try-vm-reset` to wipe the VM and start fresh.

None of these actions affect the host's disks, bootloader, or bare-metal NixOS installation.

---

## 11. What is intentionally not ready

Some parts of the system require manual authentication or are not yet configured:

- **Tailscale:** the daemon is installed but not authenticated. Run `sudo tailscale up` inside the VM.
- **GitHub CLI:** installed but not logged in. Run `gh auth login`.
- **Flatpak / Flathub:** Flatpak is installed, but the Flathub remote is not pre-configured. Run `flatpak remote-add --user flathub https://flathub.org/repo/flathub.flatpakrepo`.
- **Real backup target:** `restic` is installed and the local restore drill works, but an external backup destination is not configured.
- **Steam / GPU / Vulkan:** packages are present, but real performance validation needs bare metal.
- **Bare-metal host:** `ff-baremetal` is a placeholder. `make switch`, `make install-baremetal`, and `make format-disk` are guarded and refuse by default.

---

## 12. Safety notes

- The Makefile targets in this guide only operate on the KVM demo host `ff-nixos-replica-vm`.
- Dangerous targets (`switch`, `install-baremetal`, `format-disk`) are guarded and require a human-created `.human-approved-baremetal` file. They still only print next steps and do not perform destructive actions automatically.
- `make try-vm-stop` does not delete the persistent disk.
- `make try-vm-reset` asks you to type `reset` before it stops, deletes, recreates, and starts the VM.
- The persistent VM uses `--security type=none` so QEMU can access `/nix/store`. This is acceptable for a local test bench but would not be appropriate for a production server.

---

## 13. Next steps

- Read the full manual test checklist in [docs/PERSISTENT_VM.md](docs/PERSISTENT_VM.md).
- See [docs/COMMANDS.md](docs/COMMANDS.md) for the complete command suite.
- See [docs/TROUBLESHOOTING.md](docs/TROUBLESHOOTING.md) if something goes wrong.
- See [docs/RELEASE.md](docs/RELEASE.md) for the release-ready criteria this project is working toward.
