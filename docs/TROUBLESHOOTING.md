# Troubleshooting

Common problems when building or running the KVM demo VM, and how to recover safely. All paths are relative to the repository at `/home/ff/Documents/Projects/nixos-homelab`.

- Persistent VM name: `ff-nixos-replica-vm-persistent`
- Persistent disk: `~/.local/share/libvirt/images/ff-nixos-replica-vm-persistent.qcow2`
- Persistent SSH: `ssh -p 2223 ff@localhost`
- Ephemeral SSH: `ssh -p 2222 ff@localhost`

---

## `make build-vm` fails

**Symptom:** `make build-vm` exits with a Nix evaluation or build error.

**Common causes:**

- Flakes are not enabled.
- Nix version is too old.
- Network is offline or a flake input cannot be fetched.
- The repository is not at `/home/ff/Documents/Projects/nixos-homelab` and relative paths break.

**Fix:**

```bash
cd /home/ff/Documents/Projects/nixos-homelab
nix --version                    # expect 2.34+ with flakes
nix flake check --no-build .     # check evaluation without building
nix flake metadata .             # verify flake inputs resolve
```

If `nixos-rebuild` is not on PATH, use:

```bash
nix run nixpkgs#nixos-rebuild -- build-vm --flake .#ff-nixos-replica-vm
```

After fixing the error, run `make build-vm` again.

---

## `make try-vm` says the VM runner is not found

**Symptom:** `Error: VM runner not found at ./result/bin/run-ff-nixos-replica-vm-vm`.

**Cause:** The ephemeral `run-vm*` targets check for `./result/bin/run-ff-nixos-replica-vm-vm`, but `make try-vm` should build it first. If the build was interrupted or `make clean` was run, the `./result` symlink is missing.

**Fix:**

```bash
cd /home/ff/Documents/Projects/nixos-homelab
make build-vm
make try-vm
```

---

## The VM starts but SSH on port 2223 fails

**Symptom:** `ssh -p 2223 ff@localhost` hangs or returns `Connection refused`.

**Common causes:**

- The VM has not finished booting yet.
- Another process is already using port 2223.
- The libvirt domain was created but not started.
- SSH inside the VM is not ready.

**Fix:**

```bash
make try-vm-status
# wait 30-60 seconds, then try again
ssh -p 2223 ff@localhost
```

Check for a port conflict:

```bash
ss -tlnp | grep 2223
```

If another service owns the port, stop it or change the forwarded port in the create script.

If the domain is shut off, start it:

```bash
make try-vm-start
```

---

## GDM shows the wrong date or time

**Symptom:** The top-bar clock on the GDM login screen shows a stale date/time (for example, `Jun 20 00:09` instead of the current time).

**Cause:** The NixOS test VM has no NTP daemon installed. The guest time is set from the host RTC at boot. If the host RTC is wrong, or if an old screenshot is being viewed, the guest clock appears stale.

**Fix:**

1. Verify the host clock:

   ```bash
   date
   ```

2. Shut down the VM:

   ```bash
   make try-vm-stop
   ```

3. Correct the host clock if needed.

4. Start the VM again:

   ```bash
   make try-vm-start
   ```

5. Inside the VM, run:

   ```bash
   timedatectl status
   date
   ```

`lennert-doctor` will continue to report `clock/time sync` as `WARN` because there is no active NTP daemon. That warning is expected and documented.

---

## virt-manager cannot connect or does not show the VM

**Symptom:** `virt-manager` shows no domain, or opening the console fails.

**Common causes:**

- virt-manager is connected to `qemu:///system` instead of `qemu:///session`.
- Your user is not in the `libvirt` group.
- `libvirtd` is not running.

**Fix:**

1. Start `libvirtd`:

   ```bash
   systemctl start libvirtd
   systemctl enable libvirtd
   ```

2. Add your user to the `libvirt` group and log out/in:

   ```bash
   sudo usermod -aG libvirt $USER
   ```

3. In virt-manager, use the URI `qemu:///session`.

4. List domains from the terminal:

   ```bash
   virsh --connect qemu:///session list --all
   ```

---

## Domain creation fails with permission denied on `/nix/store`

**Symptom:** `make vm-persistent-create` fails with SELinux or permission errors accessing `/nix/store`.

**Cause:** The default libvirt MAC sandbox blocks QEMU from reading `/nix/store` paths.

**Fix:**

The create script already passes `--security type=none` to disable the MAC sandbox for this specific VM. If you are creating the domain manually, include that option. This is acceptable for a local test bench but not for a production server.

---

## Port conflict on 5900 (SPICE) or 2223 (SSH)

**Symptom:** The VM fails to start, or the SPICE console/SSH is unreachable.

**Cause:** Another libvirt domain, QEMU process, or host service is already bound to the port.

**Fix:**

Find the owner:

```bash
ss -tlnp | grep -E '2223|5900'
lsof -i :2223
lsof -i :5900
```

Stop the conflicting service or VM, then start `ff-nixos-replica-vm-persistent` again:

```bash
make try-vm-stop
make try-vm-start
```

---

## `make try-vm-reset` asks for `reset` and then aborts

**Symptom:** After typing a response, the command prints `Aborted.`

**Cause:** The command requires the exact string `reset` (lowercase, no extra characters) to proceed. This is intentional; it prevents accidental data loss.

**Fix:**

Type exactly `reset` and press Enter. If you want to keep the disk, use `make try-vm-stop` instead.

---

## `nix flake check --no-build` fails offline

**Symptom:** `lennert-doctor` reports `flake health: WARN` when the network is down.

**Cause:** `nix flake check --no-build` may need to fetch locked inputs if they are not already in the local store.

**Fix:**

Run the check while online. Once the inputs are cached locally, the check can succeed offline. This is not a release blocker if the failure is purely due to network absence, but it does prevent `release_readiness: PASS` until it can be re-run online.

---

## Changes inside the VM are lost

**Symptom:** Files created in `/home/ff` disappear after a reset or rebuild.

**Cause:**

- `make try-vm-reset` deletes the persistent disk.
- `make vm-persistent-delete` deletes the disk.
- The ephemeral `make run-vm*` runner does not persist anything.

**Fix:**

Use the persistent VM for changes you want to keep:

```bash
make try-vm-start
```

Avoid `make try-vm-reset` unless you intend to wipe the disk. If you need a snapshot before an experiment, copy the qcow2 file manually:

```bash
cp ~/.local/share/libvirt/images/ff-nixos-replica-vm-persistent.qcow2 \
   ~/.local/share/libvirt/images/ff-nixos-replica-vm-persistent-backup.qcow2
```

---

## `make switch` / `make install-baremetal` / `make format-disk` is refused

**Symptom:** The target prints an error about being guarded and refuses to run.

**Cause:** These targets are refused by default to prevent accidental bare-metal activation or disk formatting.

**Fix:**

Use safe alternatives:

```bash
make build-vm                # build the KVM demo VM
make try-vm                  # start the persistent VM
lennert-doctor               # health check
lennert-hw-scan              # hardware compatibility
lennert-migration-readiness  # migration readiness
```

If you genuinely intend to perform a guarded action, read `docs/INSTALL_SAFETY.md`, create a scoped approval file under `.local-approvals/`, and re-run the target. The target will still only print manual next steps.

---

## `lennert-doctor` reports `BLOCKED` overall

**Symptom:** Inside the VM, `lennert-doctor` shows `Overall: BLOCKED`.

**Cause:** The `bare-metal approval` check is `BLOCKED` because the bare-metal approval file is absent. This is expected and correct. The VM is not bare metal, and the guard should remain in place.

**Fix:**

No fix needed. Do not create `/etc/lennertnixos/baremetal-approved` or `.local-approvals/` inside the VM just to silence the check.

---

## `lennert-doctor` reports `release_readiness: SKIP`

**Symptom:** Inside the VM, `lennert-doctor --json` shows `release_readiness.verdict: SKIP`.

**Cause:** The release-readiness assessment needs the repository root to verify StateSpec files, flake health, and VM test availability. Inside the VM the repo is not mounted, so the check is skipped.

**Fix:**

Run `lennert-doctor` on the host with the repository at `/home/ff/Documents/Projects/nixos-homelab` for a meaningful release verdict. Inside the VM, focus on the per-check report.

---

## `lennert-doctor` reports `disk space` WARN

**Symptom:** The doctor output shows `/ is NN% full` with a warning threshold.

**Cause:** The VM disk or host `/` is filling up. Nix store garbage, old generations, or large qcow2 disks can consume space.

**Fix:**

On the host:

```bash
nix-collect-garbage -d
df -h /
```

Inside the VM:

```bash
sudo nix-collect-garbage -d
df -h /
```

If the qcow2 is too large and you do not need the data, reset the VM:

```bash
make try-vm-reset
```

---

## `backup status` WARN

**Symptom:** `lennert-doctor` reports `backup status: WARN` with detail "no real backup target configured yet".

**Cause:** The repo installs `restic` and provides `lennert-backup-demo`, but no external backup repository is configured.

**Fix:**

This is expected. To verify the local restore drill works:

```bash
lennert-backup-demo
```

To silence the warning, configure a real backup target (tracked as backlog item BL-028). See [docs/BACKUP_RESTORE.md](docs/BACKUP_RESTORE.md).

---

## `lennert-hw-scan` reports missing optional tools

**Symptom:** The scanner output lists tools under `Missing optional tools` and may show `scan_verdict: WARN`.

**Cause:** The scanner uses common Linux utilities, but not every distro installs them by default. Missing tools reduce detail; they do not make the scan fail.

**Fix:**

On Fedora:

```bash
sudo dnf install pciutils usbutils util-linux iproute2 mokutil
```

On NixOS, `modules/lennert-cli/default.nix` installs these declaratively. If you run the script outside the NixOS configuration, use:

```bash
nix shell nixpkgs#pciutils nixpkgs#usbutils nixpkgs#util-linux nixpkgs#iproute2 nixpkgs#mokutil
```

---

## `lennert-hw-scan` exits with code 1

**Symptom:** Running `lennert-hw-scan` returns exit code `1`.

**Cause:** Exit code `1` means the scan completed but found warnings or migration risk signals. This is intentional and common on real hardware. It is not a crash.

**Fix:**

Read the `Warnings:` and `Risk notes:` sections. Address blockers before any bare-metal attempt. Scripts that call the scanner should explicitly accept exit codes `0` and `1` as successful completion.

---

## `lennert-hw-scan` exits with code 2

**Symptom:** Running `lennert-hw-scan` returns exit code `2`.

**Cause:** Exit code `2` means the scanner itself failed or could not run meaningfully. Common causes:

- Running on a non-Linux platform.
- Missing required tooling to the point that no meaningful report can be produced.
- Permission errors reading `/proc/cpuinfo` or other basic system files.

A scan that completes but finds warnings or blockers returns exit code `1`, not `2`.

**Fix:**

Run on Linux. Verify basic commands work:

```bash
uname -m
cat /proc/cpuinfo
```

If the problem persists, run with `--json` and inspect the `blockers` field.

---

## `lennert-hw-scan` shows `--no-redact` warning

**Symptom:** Output contains a `WARNING: --no-redact was requested` banner.

**Cause:** You passed `--no-redact`. This is intentional.

**Fix:**

If you did not mean to expose identifiers, remove `--no-redact`. If you do need unredacted output, review it before sharing and do not commit it.

---

## `lennert-doctor` reports `hardware compatibility` SKIP

**Symptom:** `lennert-doctor` shows `hardware compatibility: SKIP`.

**Cause:** `lennert-doctor` only runs the hardware scan on bare-metal or unknown-VM hosts. Inside the KVM demo VM, the check is intentionally skipped. On the host, SKIP means `lennert-hw-scan` is not on PATH and not found in the repo root, or the scan timed out after 15 seconds.

**Fix:**

On the host with the repo:

```bash
cd /home/ff/Documents/Projects/nixos-homelab
scripts/bin/lennert-hw-scan --json
```

If the scanner is slow, check whether `lspci`, `ip`, or other probes hang. `lennert-doctor` uses a 15-second timeout to stay fast.

---

## Safe reset / delete procedure

If you want to start completely fresh:

```bash
cd /home/ff/Documents/Projects/nixos-homelab
make try-vm-stop          # graceful shutdown
make vm-persistent-delete # interactive confirmation
rm -f ./result            # remove the VM runner symlink
make clean                # same as above
make build-vm             # rebuild
make try-vm               # recreate and start
```

This removes only:

- The libvirt domain `ff-nixos-replica-vm-persistent`.
- The disk at `~/.local/share/libvirt/images/ff-nixos-replica-vm-persistent.qcow2`.
- The `./result` symlink inside the repo.

It does **not** delete the Nix store, the repository, or any other libvirt domains.
