# Release Process

This document defines what "release-ready" means for Lennert's NixOS Edition and the checklist used before a version is tagged on GitHub. The project is currently a shareable foundation, not a finished distribution, so the criteria are honest about what is validated and what remains unsupported.

- Repository: `https://github.com/lennertvhoy/nixos-homelab`
- Local path: `/home/ff/Documents/Projects/nixos-homelab`
- Demo host: `ff-nixos-replica-vm`
- Persistent VM: `ff-nixos-replica-vm-persistent`

---

## 1. What release-ready means

A release-ready commit is one where:

1. The flake evaluates cleanly.
2. The KVM demo VM builds and boots automatically.
3. The persistent libvirt VM can be created, started, and reached by SSH.
4. `lennert-doctor` reports `release_readiness: PASS` on the host with the repository.
5. Required VM evidence is captured.
6. StateSpec files are consistent and reflect current truth.
7. No known blockers exist that would mislead a contributor about safety or functionality.

Release-ready does **not** mean:

- Bare-metal installation is supported.
- All manual auth steps are pre-configured.
- A real backup target is configured.
- Gaming/GPU performance is validated.
- CI/CD is fully automated.

---

## 2. Required validation commands

Run these commands on the host with the repository at `/home/ff/Documents/Projects/nixos-homelab` and confirm each passes:

```bash
cd /home/ff/Documents/Projects/nixos-homelab
make test-fast
make test-vm-boot
nix flake check --no-build .
python3 scripts/check_state_docs.py --bootstrap-gate
make vm-persistent-status
make safety-check
lennert-migration-readiness
lennert-migration-readiness --json
virsh --connect qemu:///session list --all
```

Inside the persistent VM, run:

```bash
ssh -p 2223 ff@localhost lennert-doctor
ssh -p 2223 ff@localhost lennert-doctor --json
ssh -p 2223 ff@localhost lennert-first-run --dry-run
ssh -p 2223 ff@localhost lennert-hw-scan --json
```

On the host, the final release gate is:

```bash
lennert-doctor
```

Expected result:

- `release_readiness.verdict` is `PASS` (or `WARN` with documented, acceptable warnings).
- No blockers remain that are not explicitly accepted by Lennert.

### Host hardware compatibility scan

Before declaring a release candidate ready for broader sharing, run the hardware scanner on the host:

```bash
cd /home/ff/Documents/Projects/nixos-homelab
lennert-hw-scan
lennert-hw-scan --json
```

Acceptable outcomes:

- `scan_verdict` is `PASS` — the host has no known blockers and few warnings.
- `scan_verdict` is `WARN` — acceptable only if every warning is documented (e.g., Secure Boot, missing optional tools, encrypted disk) and explicitly accepted by Lennert.
- `scan_verdict` is `BLOCKED` — not releasable until blockers are resolved or accepted as out-of-scope for the current release.

The scan must be redacted by default. Do not commit `--no-redact` output.

---

## 3. Required VM evidence

Capture evidence under `Evidence/YYYYMMDD-persistent-virt-manager-vm/` (or the backlog-specific evidence directory). Expected artifacts include:

1. **GDM login screen** showing the current date and time in the top bar.
2. **GNOME desktop** after login, showing the default wallpaper and app grid.
3. **Terminal window** with the starship prompt.
4. **`lennert-doctor` text output** from inside the VM.
5. **`lennert-doctor --json` output** from inside the VM, showing `vm_mode: persistent-libvirt` and `release_readiness`.
6. **`timedatectl status` output** showing timezone `Europe/Brussels` and the correct local time.
7. **`make vm-persistent-status` output** from the host.
8. **`make test-vm-boot` log** showing a successful automated boot test.

Screenshots should be compressed before committing. See [docs/assets/README.md](docs/assets/README.md) for naming, location, and compression guidance.

---

## 4. Required StateSpec updates

Before tagging, update these files if any truth changed during the slice:

- `STATUS.md` — short human-readable snapshot of current state.
- `PROJECT_STATE.yaml` — structured current truth.
- `PROJECT_DNA.yaml` — stable architecture contract (only if the architecture changed).
- `PROJECT_ADAPTER.yaml` — runtime/vocabulary adapter (only if the adapter changed).
- `NEXT_ACTIONS.md` — active queue only; move completed items to `WORKLOG.md`.
- `BACKLOG.md` — update status of affected backlog items.
- `WORKLOG.md` — append what was done, verified, and decided.

Run the StateSpec gate to confirm consistency:

```bash
python3 scripts/check_state_docs.py --bootstrap-gate
```

---

## 5. Required doctor output

On the host with the repository:

```bash
cd /home/ff/Documents/Projects/nixos-homelab
lennert-doctor
```

Acceptable outcomes:

- `release_readiness: PASS` — ideal.
- `release_readiness: WARN` — acceptable only if every warning is documented in the release notes and explicitly accepted by Lennert.
- `release_readiness: BLOCKED` — not releasable until blockers are resolved.
- `release_readiness: SKIP` — not releasable; run inside the repository on a host with Nix and libvirt.

Inside the VM, `release_readiness: SKIP` is expected because the repository root is not present there. The in-VM evidence focuses on the per-check report, not the release verdict.

---

## 6. GitHub release checklist

- [ ] All required validation commands passed.
- [ ] VM evidence captured and committed under `Evidence/`.
- [ ] StateSpec files updated and the gate passes.
- [ ] `lennert-doctor` reports `release_readiness: PASS` on the host (or documented `WARN`).
- [ ] `BACKLOG.md` and `NEXT_ACTIONS.md` reflect the completed work.
- [ ] `WORKLOG.md` updated with what changed and what was verified.
- [ ] No uncommitted changes in the release candidate worktree (`git status --short` is empty).
- [ ] `flake.lock` diff reviewed if it was updated.
- [ ] Release notes drafted from the template below.
- [ ] Tag chosen according to the naming convention.
- [ ] GitHub release created from the tag with the release notes attached.
- [ ] Rollback plan documented or unchanged since last release.

---

## 7. Tag and version naming convention

Use semantic-calendar tags that make the pre-release status obvious:

- `v0.1.0-YYYYMMDD` — early milestone (for example, `v0.1.0-20260627`).
- `vYYYY.MM.DD` — calendar release (for example, `v2026.06.27`).
- Pre-release suffixes are allowed: `v0.1.0-20260627-rc1`.

Until bare-metal installation is supported and a real backup target is configured, keep the major version at `0.x` or use calendar-only tags. Do not imply production stability.

---

## 8. Release notes template

```markdown
## Lennert's NixOS Edition vX.Y.Z-YYYYMMDD

### Highlights
- Bulleted summary of user-visible changes.

### Validation
- Host: <host OS/distro>
- `make test-fast`: PASS
- `make test-vm-boot`: PASS
- `lennert-doctor` host release_readiness: <PASS/WARN/BLOCKED/SKIP>
- Persistent VM SSH: reachable on localhost:2223

### Evidence
- Evidence/YYYYMMDD-persistent-virt-manager-vm/

### New commands / make targets
- `make try-vm` — create and start persistent VM
- `make try-vm-reset` — safe one-command reset

### Known limitations
- Real backup target not configured.
- Tailscale, GitHub CLI, and Flathub require manual auth.
- Bare-metal host remains a placeholder.
- Gaming/GPU validation needs bare metal.

### Upgrade / rollback
- This release is a KVM demo only. Rollback is `make try-vm-reset` or restoring the persistent disk snapshot.
```

---

## 9. Rollback plan

For a KVM-only release, rollback means returning to a known-good VM state:

1. Stop the persistent VM: `make try-vm-stop`.
2. Either reset to the release commit and run `make try-vm-reset`, or restore a qcow2 snapshot taken before the upgrade.
3. Re-run `make test-vm-boot` to confirm the automated gate still passes.
4. Re-run `lennert-doctor` on the host to confirm `release_readiness` is back to the previous verdict.

There is no automatic bare-metal rollback because bare-metal activation is not supported.

---

## 10. Known unsupported areas

These areas are intentionally not part of the release-ready definition yet:

- **Bare-metal installation:** `ff-baremetal` is a placeholder; `make switch`, `make switch-host`, `make install`, `make install-baremetal`, and `make format-disk` are guarded.
- **Install safety:** approval files are scoped and expire by default; dangerous targets only print next steps.
- **Real backup target:** only local restore drill via `lennert-backup-demo` is validated.
- **Tailscale auth:** daemon is enabled; `sudo tailscale up` is manual.
- **GitHub CLI auth:** package installed; `gh auth login` is manual.
- **Flatpak / Flathub:** package installed; remote setup is manual.
- **Gaming/GPU/Vulkan:** packages present; real performance validation requires bare metal.
- **Proprietary AI CLIs:** not installed by default.
- **Automated CI:** not wired yet.

See [BACKLOG.md](../BACKLOG.md) and [NEXT_ACTIONS.md](../NEXT_ACTIONS.md) for the active items that address these gaps.
