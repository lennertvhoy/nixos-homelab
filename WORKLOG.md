# WORKLOG

**Purpose:** Append-only history for completed work.

Use this file for dated session notes, verification summaries, and references to evidence artifacts.

## 2026-06-27 - BL-023: Hardware compatibility scanner hardening

**Type:** implementation / tests / docs
**Status:** COMPLETE
**Git Head:** 7c94fcfad1b07a77cde5ba709892444caa527231
**Worktree:** clean after BL-023 commit

### What changed
- Rewrote `scripts/bin/lennert-hw-scan` as a self-contained Python 3 script using only the stdlib.
  - CLI modes: default text, `--json`, `--no-redact` (with warning), `--help`.
  - Exit codes: `0` = OK, `1` = warnings, `2` = true failure / unsupported environment.
  - Stable JSON schema with `schema_version` field and migration risk classification:
    `scan_verdict` (`PASS`/`WARN`/`BLOCKED`) plus `blockers`, `warnings`, `risk_notes`.
  - Default redaction of MACs, serials, UUIDs, disk IDs, WWNs, by-id paths, and hostname.
  - Coverage: CPU/virtualization, RAM, GPU/driver notes, storage risk signals, boot mode,
    Secure Boot, TPM, redacted network, audio, display/session, battery, kernel/OS,
    KVM/libvirt readiness, Nix availability, missing tools.
- Added `scripts/test_hw_scan.py` with parser and redaction unit tests using `fixtures/hw_scan_fake/`.
- Updated `scripts/test-vm-smoke.sh` to validate the scanner and accept exit code `1` as a warning.
- Integrated best-effort hardware scan into `scripts/bin/lennert-doctor` with a 15-second timeout;
  doctor stays fast and non-fragile.
- Added `python3` to `modules/lennert-cli/default.nix` system packages so the script works inside
  the NixOS VM from declarative packages.
- Created `docs/HARDWARE_COMPATIBILITY.md` documenting the JSON schema, risk classification,
  privacy behavior, VM-limited output, and troubleshooting.
- Updated `docs/COMMANDS.md`, `docs/RELEASE.md`, and `docs/TROUBLESHOOTING.md` with scanner details.
- Rebuilt persistent libvirt VM `ff-nixos-replica-vm-persistent` to pick up the new scanner.
- Updated StateDD: `STATUS.md`, `PROJECT_STATE.yaml`, `NEXT_ACTIONS.md`, `BACKLOG.md`,
  `WORKLOG.md`, `docs/EVIDENCE_LOG.md`.

### Verification
- `make test-fast` passed 38/38.
- `make test-vm-boot` passed 9/9 (includes `lennert-hw-scan --json` inside the ephemeral VM).
- `nix flake check --no-build` passed.
- `python3 scripts/check_state_docs.py --bootstrap-gate` passed.
- `python3 scripts/test_hw_scan.py` passed 14/14.
- Host `lennert-hw-scan`: `scan_verdict` PASS, exit 0.
- Host `lennert-hw-scan --json`: valid JSON, redacted, exit 0.
- Persistent VM `lennert-hw-scan`: `scan_verdict` BLOCKED, exit 2 (expected VM limitations:
  no nested virt flags, BIOS boot mode, < 8 GiB RAM, /dev/kvm missing).
- Host `lennert-doctor`: `release_readiness` PASS, `hardware compatibility` OK.
- Persistent VM `lennert-doctor`: `hardware compatibility` SKIP (not applicable inside demo VM).

### Evidence
- `Evidence/011-2026-06-27-bl023-hardware-compatibility-scanner/baseline-validation-summary.md`
- `Evidence/011-2026-06-27-bl023-hardware-compatibility-scanner/host-scan-redacted.txt`
- `Evidence/011-2026-06-27-bl023-hardware-compatibility-scanner/host-scan-redacted.json`
- `Evidence/011-2026-06-27-bl023-hardware-compatibility-scanner/vm-scan-redacted.txt`
- `Evidence/011-2026-06-27-bl023-hardware-compatibility-scanner/vm-scan-redacted.json`
- `Evidence/011-2026-06-27-bl023-hardware-compatibility-scanner/redaction-proof.txt`
- `Evidence/011-2026-06-27-bl023-hardware-compatibility-scanner/doctor-integration-proof.txt`
- `Evidence/011-2026-06-27-bl023-hardware-compatibility-scanner/validation-logs.txt`

## 2026-06-27 - BL-022: Try-it / release path

**Type:** implementation / docs / release foundation
**Status:** COMPLETE
**Git Head:** 3ef454c7fda6e0d82b5282a4e2511fcc0e55e1ea (before this slice's commit)
**Worktree:** dirty (Makefile, scripts, docs, evidence, state files)

### What changed
- Added try-it make targets in `Makefile`:
  - `make try-vm` — build, create, start, and show status of the persistent VM.
  - `make try-vm-start`, `make try-vm-status`, `make try-vm-stop` — safe aliases.
  - `make try-vm-reset` — stop, delete, recreate, and start the persistent VM with `reset` confirmation.
- Hardened `scripts/bin/lennert-doctor`:
  - Added `release_readiness` verdict (`PASS/WARN/BLOCKED/SKIP`) with `blockers` and `warnings` arrays.
  - Added `host/profile identity` check reading `/etc/lennertnixos/profile`.
  - Added `libvirt/KVM host readiness` check verifying `virsh qemu:///session` connectivity.
  - Fixed Tailscale logged-out detection bug caused by `set -o pipefail` and `tailscale status` exiting 1 when logged out.
  - Fixed the same pipefail issue in the first-run onboarding tailscale check.
- Added `lennert-doctor --json` structure validation to `scripts/test-vm-smoke.sh`.
- Rebuilt the persistent libvirt VM `ff-nixos-replica-vm-persistent` so it runs the new `lennert-doctor`.
- Created documentation:
  - `docs/TRY_IT_IN_KVM.md` — complete clone/build/run guide for external contributors.
  - `docs/RELEASE.md` — release-ready definition, validation commands, evidence list, GitHub checklist, tag naming, rollback plan, known unsupported areas.
  - `docs/TROUBLESHOOTING.md` — common VM/build/SSH/time-sync issues and safe reset procedure.
  - `docs/BACKUP_RESTORE.md` — backup/restore skeleton, current blockers, next backlog item.
  - `docs/assets/README.md` — screenshot conventions and expected release assets.
- Updated documentation:
  - `README.md` — polished quick-start, try-it aliases, manual-auth table, link to `docs/BACKUP_RESTORE.md`.
  - `docs/PERSISTENT_VM.md` — alias table, safe reset section, updated time-sync note.
  - `docs/COMMANDS.md` — `release_readiness` documentation and try-it make targets.
- Updated StateDD: `STATUS.md`, `PROJECT_STATE.yaml`, `NEXT_ACTIONS.md`, `BACKLOG.md`, `WORKLOG.md`, `docs/EVIDENCE_LOG.md`.

### Verification
- `make test-fast` passed 35/35.
- `make test-vm-boot` passed 9/9.
- `nix flake check --no-build` passed.
- `python3 scripts/check_state_docs.py --bootstrap-gate` passed.
- `make vm-persistent-status` works and `virsh list --all` shows `ff-nixos-replica-vm-persistent` running.
- Inside the persistent VM:
  - `timedatectl status` shows correct local time and `NTP service: n/a`.
  - `lennert-doctor` reports `clock/time sync` as WARN with the expected detail.
  - `lennert-doctor --json` is valid and includes `release_readiness` with `verdict: SKIP` (expected inside VM).
  - `lennert-first-run --dry-run` prints all onboarding steps.
- On the host with the repository:
  - `lennert-doctor` reports `release_readiness: PASS`.
- GDM screenshot `Evidence/010-2026-06-27-bl022-try-it-release-path/gdm-time.png` shows `Jun 27 15:19`, proving the earlier `Jun 20 00:09` screenshot was stale evidence.
- Clean-clone-like smoke test from `/tmp/nixos-homelab-smoke` passed `make test-fast` 35/35.

### Evidence
- `Evidence/010-2026-06-27-bl022-try-it-release-path/00-baseline-validation.txt`
- `Evidence/010-2026-06-27-bl022-try-it-release-path/01-clean-clone-smoke.txt`
- `Evidence/010-2026-06-27-bl022-try-it-release-path/02-vm-persistent-status.txt`
- `Evidence/010-2026-06-27-bl022-try-it-release-path/03-time-sync-proof.txt`
- `Evidence/010-2026-06-27-bl022-try-it-release-path/04-doctor-text.txt`
- `Evidence/010-2026-06-27-bl022-try-it-release-path/05-doctor-json.json`
- `Evidence/010-2026-06-27-bl022-try-it-release-path/06-try-it-path.txt`
- `Evidence/010-2026-06-27-bl022-try-it-release-path/07-host-release-readiness.txt`
- `Evidence/010-2026-06-27-bl022-try-it-release-path/08-first-run-dry-run.txt`
- `Evidence/010-2026-06-27-bl022-try-it-release-path/gdm-time.png`
- `Evidence/010-2026-06-27-bl022-try-it-release-path/gnome-desktop.png`

### Risks / Honest notes
- The NixOS test VM image still has no NTP daemon installed. Time is set from the host RTC at boot and is reported as WARN by `lennert-doctor`. Current evidence shows the host RTC is correct, but this remains a warning for long-running or offline VMs.
- The GNOME desktop screenshot after login was captured automatically but did not show a fully loaded desktop because GDM automated login via desktop input injection did not complete. The GDM screenshot and SSH-based command evidence are sufficient to prove the VM is functional.
- A real backup target is not configured; `docs/BACKUP_RESTORE.md` documents this as a blocker for bare-metal readiness.
- Bare-metal activation remains guarded; the repo is release-ready only for KVM demo use.

### Next recommended action
- Execute [BL-023] hardware compatibility scanner hardening.

## 2026-06-27 - BL-021B / BL-020.6: Doctor clock/time-sync check and persistent VM manual UX smoke test

**Type:** follow-up / verification
**Status:** COMPLETE
**Git Head:** 8e4e8ce (before this slice's commit)
**Worktree:** dirty (scripts, docs, evidence, state files)

### What changed
- Added a `clock/time sync` health check to `scripts/bin/lennert-doctor`.
  - Reports timezone, current time, and NTP daemon status.
  - Reports OK when an NTP daemon is active or NTP is synchronized.
  - Reports WARN for the NixOS test VM, which has no NTP daemon and relies on host RTC.
- Updated `docs/COMMANDS.md` to document the new check.
- Performed a manual graphical UX smoke test inside the persistent libvirt VM `ff-nixos-replica-vm-persistent`:
  - GDM login screen reached with correct current time.
  - Logged in as `ff`; GNOME desktop loaded with NixOS welcome tour.
  - Opened Ghostty terminal with Super+Return.
  - Ran `lennert-doctor`, `lennert-doctor --json`, and `lennert-first-run --dry-run`.
  - Verified reboot persistence with a marker file and correct time after reboot.
- Captured screenshots and command output in `Evidence/009-2026-06-27-persistent-virt-manager-vm/`.
- Updated `Evidence/009-2026-06-27-bl021-doctor-health-check/doctor-proof.md` to include the clock/time-sync check.
- Updated `docs/PERSISTENT_VM.md` with the exact manual test checklist and time-sync note.
- Updated StateDD: `STATUS.md`, `PROJECT_STATE.yaml`, `NEXT_ACTIONS.md`, `WORKLOG.md`, `docs/EVIDENCE_LOG.md`.

### Verification
- `make test-fast` passed 34/34.
- `make test-vm-boot` passed 9/9.
- `nix flake check --no-build` passed.
- `python3 scripts/check_state_docs.py --bootstrap-gate` passed.
- Inside the persistent VM:
  - `timedatectl status` showed correct local time and `NTP service: n/a`.
  - `lennert-doctor` reported `clock/time sync` as WARN with the expected detail.
  - Reboot marker file `~/persistent-vm-smoke-test-marker.txt` survived reboot.
- The stale time (`Jun 20 00:09`) observed by the CTO was not reproduced; the guest clock matched the host RTC after boot.

### Evidence
- `Evidence/009-2026-06-27-persistent-virt-manager-vm/persistent-vm-proof.md`
- `Evidence/009-2026-06-27-persistent-virt-manager-vm/persistent-vm-gdm.png`
- `Evidence/009-2026-06-27-persistent-virt-manager-vm/persistent-vm-desktop.png`
- `Evidence/009-2026-06-27-persistent-virt-manager-vm/persistent-vm-terminal.png`
- `Evidence/009-2026-06-27-persistent-virt-manager-vm/persistent-vm-reboot-gdm.png`
- `Evidence/009-2026-06-27-persistent-virt-manager-vm/persistent-vm-commands.txt`
- `Evidence/009-2026-06-27-bl021-doctor-health-check/doctor-proof.md`
- `Evidence/009-2026-06-27-bl021-doctor-health-check/persistent-vm-doctor.json`
- `Evidence/009-2026-06-27-bl021-doctor-health-check/host-doctor.json`
- `docs/EVIDENCE_LOG.md` entries `EV-2026-06-27-002`, `EV-2026-06-27-003`, and `EV-2026-06-27-004`

### Risks / Honest notes
- The NixOS test VM image has no NTP daemon installed. Time is set from the host RTC at boot and is reported as WARN by `lennert-doctor`. This is acceptable for a test VM but must be addressed before any production or long-running deployment.
- QEMU monitor `send-key` had to be sent one key at a time with delays for the GDM password to be accepted; this is a test-automation quirk, not a product bug.
- After reboot, automatic graphical re-login via send-key did not succeed on the first attempt, but persistence was proven via SSH and the GDM screen showed the correct time.

### Next recommended action
- Execute [BL-022] try-it / release path.

## 2026-06-27 - BL-020.5 + BL-021: Persistent libvirt VM and doctor health-check command

**Type:** implementation
**Status:** COMPLETE
**Git Head:** 8e4e8ce
**Worktree:** dirty (scripts, docs, evidence, state files)

### What changed
- Added BL-020.5 persistent libvirt/virt-manager test VM:
  - Created `scripts/vm-persistent-common.sh` and `scripts/vm-persistent-{create,start,stop,rebuild,delete,status}.sh`.
  - Added `make vm-persistent-{create,start,stop,rebuild,delete,status}` targets to `Makefile`.
  - Created `docs/PERSISTENT_VM.md` with management, virt-manager, SSH, and manual-test instructions.
  - The persistent domain `ff-nixos-replica-vm-persistent` uses a persistent qcow2 disk at
    `~/.local/share/libvirt/images/ff-nixos-replica-vm-persistent.qcow2`, SPICE display, and SSH on localhost:2223.
  - Delete script targets only the expected domain/disk and requires confirmation.
- Implemented/verified BL-021 doctor / health-check command:
  - Rewrote `scripts/bin/lennert-doctor` to detect VM mode (`bare-metal`, `persistent-libvirt`, `ephemeral-build-vm`, `vm-other`).
  - Added checks: host identity, required commands, container stack readiness, VM/KVM readiness, first-run onboarding status,
    persistent VM availability, StateDD consistency.
  - Updated `docs/COMMANDS.md` to document the new checks and JSON output.
- Captured evidence in `Evidence/009-2026-06-27-persistent-virt-manager-vm/` and
  `Evidence/009-2026-06-27-bl021-doctor-health-check/`.
- Updated StateDD: `STATUS.md`, `PROJECT_STATE.yaml`, `NEXT_ACTIONS.md`, `BACKLOG.md`, `WORKLOG.md`, `docs/EVIDENCE_LOG.md`.

### Verification
- `make test-fast` passed 34/34.
- `make test-vm-boot` passed 9/9.
- `nix flake check --no-build` passed.
- `python3 scripts/check_state_docs.py --bootstrap-gate` passed.
- Persistent VM created/started/rebuilt via repo scripts; appears in `virsh list --all`; SSH on localhost:2223 works.
- `lennert-doctor --json` runs without errors inside the persistent VM and on the host, reports every documented area.
- `lennert-first-run --dry-run` runs inside the persistent VM without errors.

### Evidence
- `Evidence/009-2026-06-27-persistent-virt-manager-vm/persistent-vm-proof.md`
- `Evidence/009-2026-06-27-persistent-virt-manager-vm/persistent-vm-status.txt`
- `Evidence/009-2026-06-27-persistent-virt-manager-vm/virsh-list-all.txt`
- `Evidence/009-2026-06-27-persistent-virt-manager-vm/persistent-vm-nixos-version.txt`
- `Evidence/009-2026-06-27-persistent-virt-manager-vm/persistent-vm-first-run.txt`
- `Evidence/009-2026-06-27-bl021-doctor-health-check/doctor-proof.md`
- `Evidence/009-2026-06-27-bl021-doctor-health-check/persistent-vm-doctor.json`
- `Evidence/009-2026-06-27-bl021-doctor-health-check/host-doctor.json`
- `docs/EVIDENCE_LOG.md` entries `EV-2026-06-27-002` and `EV-2026-06-27-003`

### Next recommended action
- Execute [BL-022] try-it / release path.

## 2026-06-27 - BL-020: Verify first-run setup wizard inside ff-nixos-replica-vm

**Type:** verification
**Status:** COMPLETE
**Git Head:** c6ee0fe
**Worktree:** dirty (evidence, state files)

### What changed
- Verified BL-020 first-run setup wizard inside the NixOS KVM replica.
- Ran `make test-fast` (21/21 passed) and `make test-vm-boot` (9/9 passed).
- Confirmed `lennert-first-run --dry-run` executes without errors inside the VM and covers timezone/keyboard/language checks, Git identity, GitHub CLI auth, Tailscale auth, Flathub setup, SSH key generation, browser profile notes, and AI CLI auth notes.
- Captured evidence in `Evidence/008-2026-06-27-bl020-first-run-wizard/`.
- Moved BL-020 to DONE in `BACKLOG.md`.
- Promoted BL-021 to active work in `NEXT_ACTIONS.md`.
- Updated StateDD: `STATUS.md`, `PROJECT_STATE.yaml`, `NEXT_ACTIONS.md`, `BACKLOG.md`, `WORKLOG.md`, `docs/EVIDENCE_LOG.md`.

### Verification
- `make test-fast` passed 21/21.
- `make test-vm-boot` passed 9/9.
- `nix flake check --no-build` passed during `make test-fast`.
- Inside-VM `lennert-first-run --dry-run | head -20` produced expected output.
- VM shut down cleanly; no stray QEMU processes remain.

### Evidence
- `Evidence/008-2026-06-27-bl020-first-run-wizard/first-run-proof.md`
- `Evidence/008-2026-06-27-bl020-first-run-wizard/vm-first-run-dry-run-head.log`
- `Evidence/008-2026-06-27-bl020-first-run-wizard/test-vm-boot-console.log`
- `docs/EVIDENCE_LOG.md` entry `EV-2026-06-27-001`

### Next recommended action
- Execute [BL-021] doctor / health-check command verification and completion.

## 2026-06-19 - Bootstrap NixOS Homelab project

**Type:** bootstrap_baseline
**Status:** COMPLETE
**Git Head:** 19fda60
**Worktree:** clean

### What changed
- Cloned StateDD Template into `/home/ff/Documents/Projects/nixos-homelab`.
- Re-initialized the repo with `scripts/init_template.py new --name "NixOS Homelab"`.
- Committed initial StateDD workflow files.
- Captured baseline facts about the current Fedora Linux 44 Workstation host:
  - OS, kernel, desktop environment, session type, display scaling
  - Package managers available (dnf, rpm, flatpak)
  - Nix tooling status (absent)
  - Flatpak application list
  - RPM package count and notable packages
  - Gaming stack presence (Steam, Proton, Gamescope)
- Filled bootstrap state files: `STATUS.md`, `PROJECT_STATE.yaml`, `PROJECT_DNA.yaml`, `PROJECT_ADAPTER.yaml`, `BACKLOG.md`, `NEXT_ACTIONS.md`.

### Verification
- `git log --oneline -1` confirms initial commit `19fda60`.
- `flatpak list` and `rpm -qa` executed directly on the host.
- `uname -a` and `/etc/os-release` read directly.

### Evidence
- `docs/EVIDENCE_LOG.md` entry `EV-2026-06-19-001`

### Next recommended action
- Execute [BL-001]: write a bootstrap inventory script to capture the Fedora baseline in durable, machine-readable form.

## 2026-06-19 - Architecture lock: flake-first NixOS KVM replica

**Type:** architecture_decision
**Status:** COMPLETE
**Git Head:** d2c6623
**Worktree:** dirty (design doc, ADR, state updates)

### What changed
- Locked the architecture after CTO review:
  - Flake-first full NixOS configuration.
  - KVM replica (`ff-nixos-replica-vm`) before any bare-metal work.
  - `nixos-anywhere` reserved for later deployment only.
  - Bare-metal migration blocked until user-approved functional parity.
  - NixOS channel pinned to **26.05 "Yarara"** stable.
- Created design spec: `docs/superpowers/specs/2026-06-19-flake-first-nixos-kvm-design.md`.
- Created ADR: `docs/adr/0002-flake-first-kvm-replica-architecture.md`.
- Updated state files: `STATUS.md`, `PROJECT_STATE.yaml`, `PROJECT_DNA.yaml`, `NEXT_ACTIONS.md`, `BACKLOG.md`, `docs/EVIDENCE_LOG.md`.
- Added `Evidence/` root directory for future artifacts.
- Realigned backlog into milestone sequence BL-001 through BL-016.

### Verification
- User approved the architecture with corrections (NixOS 26.05, base VM milestone framing, evidence path, no silent Nix install).
- `git status` shows only intended new and modified files.

### Evidence
- `docs/superpowers/specs/2026-06-19-flake-first-nixos-kvm-design.md`
- `docs/adr/0002-flake-first-kvm-replica-architecture.md`

### Next recommended action
- Execute [BL-003]: create the flake skeleton pinned to `nixos-26.05`.

## 2026-06-19 - Install official Nix single-user installer

**Type:** tool_install
**Status:** COMPLETE
**Git Head:** b639be1
**Worktree:** clean (after commit)

### What changed
- Installed the official Nix package manager with the single-user installer at user request.
- Installer command: `curl -L https://nixos.org/nix/install | sh -s -- --no-daemon`
- Enabled experimental features by creating `~/.config/nix/nix.conf` with `experimental-features = nix-command flakes`.
- Sourced `/home/ff/.nix-profile/etc/profile.d/nix.sh` to activate the environment in the current session.

### Verification
- `nix --version` returns: `nix (Nix) 2.34.7`
- `cat ~/.config/nix/nix.conf` confirms `experimental-features = nix-command flakes`.

### Evidence
- `docs/EVIDENCE_LOG.md` entry `EV-2026-06-19-002` (installer version and config path)

### Next recommended action
- Execute [BL-003]: create the flake skeleton pinned to `nixos-26.05`.

## 2026-06-19 - Task 9: Build base bootable VM for ff-nixos-replica-vm

**Type:** build_verification
**Status:** COMPLETE
**Git Head:** e65729e (before worklog commit)
**Worktree:** clean (after removing untracked `result` build symlink)

### What changed
- Ran `nix flake check` successfully; all flake checks passed.
- Built the bootable KVM VM for host `ff-nixos-replica-vm`.
- Command used: `nix run nixpkgs#nixos-rebuild -- build-vm --flake .#ff-nixos-replica-vm` (nixos-rebuild not present on the Fedora host PATH, so it was provided transiently via `nix run`).
- Build completed without disabling `disko`; no disko/VM-image conflict was observed.
- Verified the VM runner script exists under the `result` symlink.

### Verification
- `nix flake check` reported `all checks passed!`
- `nixos-rebuild build-vm` reported `Done. The virtual machine can be started by running /nix/store/r8xbx381z3lxw56x2njawz7vjyn7ixd3-nixos-vm/bin/run-ff-nixos-replica-vm-vm`
- `ls -la ./result/bin/` shows `run-ff-nixos-replica-vm-vm -> /nix/store/ijxfj0h3kxd652xdswg3ry8xcq4s3bb2-run-nixos-vm`

### Evidence
- Build log: `/tmp/nixos-rebuild-build-vm.log`
- Flake check log: `/tmp/nix-flake-check.log`

### Disko notes
- No disko-related limitation encountered; `hosts/ff-nixos-replica-vm/disko.nix` remained imported for the VM build.

### Next recommended action
- Execute Task 10: run the VM and verify it boots to a usable state.

## 2026-06-20 - Task 10: Capture evidence of base NixOS VM boot

**Type:** evidence_capture
**Status:** COMPLETE
**Git Head:** e65729e
**Worktree:** dirty (evidence, worklog, gitignore)

### What changed
- Started the built VM using QEMU with VNC display and a monitor socket.
- Captured the screen via QEMU monitor `screendump` command.
- Converted the PPM screendump to PNG and saved it under
  `Evidence/2026-06-19-nixos-base-vm-boot/gnome-desktop.png`.
- Added `EV-2026-06-19-002` to `docs/EVIDENCE_LOG.md`.
- Updated `.gitignore` to ignore VM build artifacts (`result`, `*.qcow2`,
  `run-vm-*.sh`).

### Verification
- Screenshot shows the GDM login screen with user `ff` and the NixOS logo.
- `nix flake check` passed before the VM build.
- `nixos-rebuild build-vm` produced a runnable VM script.

### Evidence
- `Evidence/2026-06-19-nixos-base-vm-boot/gnome-desktop.png`
- `docs/EVIDENCE_LOG.md` entry `EV-2026-06-19-002`

### Next recommended action
- Execute Task 11: run hygiene checks, commit evidence, and finalize handoff.

## 2026-06-20 - BL-005: Desktop and development workflow parity for the NixOS KVM replica

**Type:** implementation
**Status:** COMPLETE
**Git Head:** 091e4b476908ddf250e8934b9329fcd5370f910f (pre-slice baseline)
**Worktree:** dirty (modules, home, host config, evidence, StateDD)

### What changed
- Inventoried the Fedora host's non-secret desktop/dev essentials and saved a
  concise inventory note at
  `Evidence/001-2026-06-20-bl005-desktop-dev-parity/fedora-host-inventory.md`.
- Encoded desktop/dev parity declaratively in the flake:
  - `modules/desktop/gnome.nix`: GNOME dark theme, Breeze/Papirus visuals,
    Noto/JetBrains Mono/Fira Code/Source Code Pro fonts, Ghostty + GNOME
    Console terminals, Google Chrome, Firefox, Super+Return Ghostty shortcut.
  - `modules/devtools/common.nix`: git, gh, vim, neovim, nano, VSCode build
    deps, modern CLI tools (bat, eza, zoxide, fzf, delta, lazygit, zellij,
    tmux), network/hardware inspection tools, Nix tooling (nixd, alejandra,
    nixpkgs-fmt).
  - `home/ff/home.nix`: bash aliases, starship, zoxide, fzf, bat, eza, tmux,
    git config with gh credential helper, VSCode in user profile.
  - `hosts/ff-nixos-replica-vm/default.nix`: `allowUnfree = true`, `EDITOR=nano`.
- Rebuilt the KVM VM with `nixos-rebuild build-vm --flake .#ff-nixos-replica-vm`.
- Booted the VM, logged in as `ff`, opened Ghostty, and ran `nixos-version`.
- Captured evidence in `Evidence/001-2026-06-20-bl005-desktop-dev-parity/`.
- Updated StateDD: `STATUS.md`, `PROJECT_STATE.yaml`, `NEXT_ACTIONS.md`,
  `BACKLOG.md`, `docs/EVIDENCE_LOG.md`.

### Verification
- `python3 scripts/check_state_docs.py --bootstrap-gate` passed.
- `nix flake check` passed with no warnings.
- `nixos-rebuild build-vm --flake .#ff-nixos-replica-vm` succeeded.
- VM booted to GDM, logged in, and showed the NixOS 26.05 (Yarara) welcome
  dialog in a dark GNOME session.
- Ghostty opened from the app grid and executed `nixos-version`, returning
  `26.05.20260611.a037402 (Yarara)`.

### Evidence
- `Evidence/001-2026-06-20-bl005-desktop-dev-parity/gdm-login.png`
- `Evidence/001-2026-06-20-bl005-desktop-dev-parity/desktop.png`
- `Evidence/001-2026-06-20-bl005-desktop-dev-parity/terminal4.png`
- `Evidence/001-2026-06-20-bl005-desktop-dev-parity/terminal-version2.png`
- `docs/EVIDENCE_LOG.md` entry `EV-2026-06-20-001`

### Deliberately not added
- Secrets, tokens, SSH private keys, browser profiles, API keys.
- Bare-metal migration steps or `ff-baremetal` activation.
- `nixos-anywhere` deployment.
- Gaming parity (queued for BL-009).
- Tailscale/remote access parity (queued for BL-008).
- Nested virtualization enablement (queued for BL-006).
- Host-specific agent tooling paths (kimi-code, opencode, claw, openclaw).

### Next recommended action
- Execute [BL-006]: enable nested virtualization and prove libvirt/QEMU works
  inside the replica.

## 2026-06-20 - BL-006: Virtualization/nested virtualization parity for the NixOS KVM replica

**Type:** implementation
**Status:** COMPLETE
**Git Head:** 7e395917feef50410b873e314eaa2779535dd407 (pre-slice baseline)
**Worktree:** dirty (modules, host config, evidence, StateDD)

### What changed
- Expanded `modules/virtualization/kvm.nix` to provide a complete libvirt/QEMU
  stack: `virtualisation.libvirtd` with `qemu_kvm` + `swtpm`,
  `programs.virt-manager.enable`, `virtualisation.spiceUSBRedirection`,
  guest agents (`qemuGuest`, `spice-vdagentd`), and system packages
  `qemu` and `virt-viewer`.
- Added user `ff` to the `kvm` group in
  `hosts/ff-nixos-replica-vm/default.nix`.
- Removed the obsolete `virtualisation.libvirtd.qemu.ovmf.enable` option,
  because OVMF images are now bundled with QEMU in this nixpkgs revision.
- Rebuilt the KVM VM and booted it with `-cpu host` via `QEMU_OPTS` so the
  guest sees the host's virtualization extensions.
- Proved nested virtualization inside the replica:
  - `/dev/kvm` present and accessible
  - `kvm_amd` loaded with `nested=1`
  - `libvirtd` active, `virsh` 12.2.0, `qemu-system-x86_64` 10.2.2
  - `virt-host-validate` QEMU hardware virtualization PASS
  - A real nested Alpine Linux VM booted under `-enable-kvm` inside the guest
- Captured evidence in `Evidence/002-2026-06-20-bl006-nested-virtualization-parity/`.
- Updated StateDD: `STATUS.md`, `PROJECT_STATE.yaml`, `NEXT_ACTIONS.md`,
  `BACKLOG.md`, `WORKLOG.md`, `docs/EVIDENCE_LOG.md`.

### Verification
- `python3 scripts/check_state_docs.py --bootstrap-gate` passed.
- `nix flake check` passed.
- `nix run nixpkgs#nixos-rebuild -- build-vm --flake .#ff-nixos-replica-vm`
  succeeded.
- VM booted to GDM with user `ff` and was reachable on SSH port 2222.
- Inside the VM, `/dev/kvm` exists, the `ff` user is in `libvirtd` and `kvm`,
  and a nested Alpine VM starts with SeaBIOS + Linux kernel boot under KVM.

### Evidence
- `Evidence/002-2026-06-20-bl006-nested-virtualization-parity/host-preflight.md`
- `Evidence/002-2026-06-20-bl006-nested-virtualization-parity/build-summary.md`
- `Evidence/002-2026-06-20-bl006-nested-virtualization-parity/build-log.txt`
- `Evidence/002-2026-06-20-bl006-nested-virtualization-parity/vm-login.png`
- `Evidence/002-2026-06-20-bl006-nested-virtualization-parity/nested-virt-proof.md`
- `Evidence/002-2026-06-20-bl006-nested-virtualization-parity/final-status.md`
- `docs/EVIDENCE_LOG.md` entry `EV-2026-06-20-002`

### Deliberately not added
- Secrets, tokens, SSH private keys, browser profiles, API keys.
- Bare-metal activation or `ff-baremetal` changes.
- `nixos-anywhere` deployment.
- Tailscale/remote access parity (queued for BL-008).
- Gaming parity (queued for BL-009).
- Declarative `-cpu host` passthrough in the flake (currently requires
  `QEMU_OPTS` at launch; tracked on the backlog watchlist).

### Risks / Honest notes
- Nested acceleration depends on launching the replica VM with `-cpu host`;
  the default `build-vm` runner uses `-cpu max`, which does not expose nested
  virt. A future slice should make the passthrough reproducible without manual
  `QEMU_OPTS`.
- `virt-host-validate` reports expected WARN/FAIL items for cgroup devices,
  cgroup freezer, IOMMU, and SEV inside a VM; these do not block nested KVM.

### Next recommended action
- Execute [BL-007]: configure rootless Podman and Docker compatibility in the
  flake and prove `podman run hello-world` inside the replica.

## 2026-06-20 - BL-007 through BL-012: KVM functional parity sprint

**Type:** implementation
**Status:** COMPLETE (with partial/manual-auth items)
**Git Head:** eacddd526a1c1ce3467cf6f9ddcda08ef83e1a98 (pre-sprint baseline; will advance after commit)
**Worktree:** dirty (new modules, scripts, docs, evidence, StateDD updates)

### What changed
- Implemented BL-007 in `modules/containers/podman.nix`: rootless Podman,
  Docker CLI compatibility, `podman-compose`, `buildah`, `skopeo`.
- Implemented BL-008 in `modules/remote/tailscale.nix`: Tailscale daemon,
  `pkgs.tailscale`, and firewall trust for `tailscale0`; documented manual
  auth path.
- Implemented BL-009 in `modules/gaming/default.nix`: Steam, Flatpak, VLC,
  `mesa-demos`, `vulkan-tools`, `libva-utils`; documented KVM GPU limitations.
- Implemented BL-010 in `modules/devtools/agents.nix`: Node.js, Python 3,
  git, gh, Rust toolchain; inventory of proprietary AI CLIs marked
  manual-auth-needed.
- Implemented BL-011 in `scripts/run-vm-{desktop,nested,ssh,headless}.sh`:
  reproducible VM launch scripts that check for the runner, support port
  overrides, and use the `./result` symlink.
- Implemented BL-012 in `docs/PARITY_MATRIX.md`: migration go/no-go dashboard.
- Wired all new modules into `hosts/ff-nixos-replica-vm/default.nix`.
- Updated `.gitignore` to track the reproducible launch scripts.
- Rebuilt the KVM VM, booted it with `./scripts/run-vm-nested.sh`, and ran
  inside-VM verification for every workstream.
- Captured evidence in `Evidence/003-2026-06-20-kvm-functional-parity-sprint/`.
- Updated StateDD: `STATUS.md`, `PROJECT_STATE.yaml`, `NEXT_ACTIONS.md`,
  `BACKLOG.md`, `WORKLOG.md`, `docs/EVIDENCE_LOG.md`.

### Verification
- `python3 scripts/check_state_docs.py --bootstrap-gate` passed.
- `nix flake check` passed.
- `nix run nixpkgs#nixos-rebuild -- build-vm --flake .#ff-nixos-replica-vm` succeeded.
- VM booted to GDM; SSH login as `ff` on `localhost:2222` works.
- Inside VM:
  - `podman run --rm hello-world` and `docker run --rm hello-world` succeeded.
  - Bind mount, published nginx port, and `podman-compose` service succeeded.
  - `tailscaled` active; `tailscale status` reported `Logged out.`.
  - `flatpak --version`, `steam` on PATH, `vlc --version` succeeded.
  - `node`, `npm`, `python3`, `git`, `gh`, `rustc`, `cargo` all returned versions.
  - `/dev/kvm` present and `ff` in `libvirtd`/`kvm` groups.

### Evidence
- `Evidence/003-2026-06-20-kvm-functional-parity-sprint/preflight.md`
- `Evidence/003-2026-06-20-kvm-functional-parity-sprint/build-summary.md`
- `Evidence/003-2026-06-20-kvm-functional-parity-sprint/build-log.txt`
- `Evidence/003-2026-06-20-kvm-functional-parity-sprint/vm-proof.png`
- `Evidence/003-2026-06-20-kvm-functional-parity-sprint/containers-proof.md`
- `Evidence/003-2026-06-20-kvm-functional-parity-sprint/remote-proof.md`
- `Evidence/003-2026-06-20-kvm-functional-parity-sprint/gaming-media-proof.md`
- `Evidence/003-2026-06-20-kvm-functional-parity-sprint/agent-tooling-proof.md`
- `Evidence/003-2026-06-20-kvm-functional-parity-sprint/launch-scripts-proof.md`
- `Evidence/003-2026-06-20-kvm-functional-parity-sprint/parity-matrix-summary.md`
- `Evidence/003-2026-06-20-kvm-functional-parity-sprint/optional-blockers.md`
- `Evidence/003-2026-06-20-kvm-functional-parity-sprint/final-status.md`
- `docs/EVIDENCE_LOG.md` entry `EV-2026-06-20-003`

### Deliberately not added
- Secrets, tokens, SSH private keys, browser profiles, API keys, `.env` files.
- Bare-metal activation or `ff-baremetal` changes.
- `nixos-anywhere` deployment.
- Tailscale auth key or automated tailnet join.
- Proprietary AI CLI installers or auth tokens.

### Risks / Honest notes
- BL-008 is configured but requires a human `sudo tailscale up` step.
- BL-009 package baseline is present; GPU/Proton performance cannot be
  validated inside a generic KVM VM.
- BL-010 open-source runtimes are present; proprietary AI CLIs require manual
  install and auth.
- Bare-metal migration remains blocked until user acceptance and backup/rollback
  planning are complete.

### Next recommended action
- Human acceptance testing of the running VM via VNC `:1` or SSH `localhost:2222`.
- Authenticate Tailscale inside the VM.
- Add Flathub remote and test Steam in a graphical session.
- Plan backups/rollback and create NixOS installation media (BL-013).

## 2026-06-20 - BL-013: Shareable NixOS Edition reframe

**Type:** product_reframe
**Status:** COMPLETE
**Git Head:** (to be recorded after final commit)
**Worktree:** clean (after final commit)

### What changed
- Corrected the product framing from "KVM functional parity / migration candidate"
  to "shareable NixOS Edition foundation".
- Merged the clean, pushed sprint branch `bl007-012-kvm-functional-parity-sprint`
  into `main` via fast-forward.
- Created and worked on branch `bl013-shareable-nixos-edition-reframe`.
- Rewrote `README.md` to answer the 12 required product questions.
- Created new docs:
  - `docs/PRODUCT_VISION.md`
  - `docs/SHAREABILITY_MATRIX.md`
  - `docs/SECRETS_AND_PERSONAL_STATE.md`
  - `docs/TRY_IT_IN_KVM.md`
- Updated `docs/PARITY_MATRIX.md` from migration dashboard to functional feature dashboard.
- Updated StateDD files: `STATUS.md`, `PROJECT_STATE.yaml`, `PROJECT_DNA.yaml`,
  `PROJECT_ADAPTER.yaml`, `NEXT_ACTIONS.md`, `BACKLOG.md`, `docs/EVIDENCE_LOG.md`.
- Added `modules/README.md` documenting module categories and shareability boundary.
- Added `Makefile` with safe demo entrypoints (`check`, `build-vm`, `run-vm`,
  `run-vm-nested`, `run-vm-ssh`, `run-vm-headless`, `clean`).
- Preserved all BL-007 to BL-012 implementation files and evidence.

### Verification
- `python3 scripts/check_state_docs.py --bootstrap-gate` passed.
- `nix flake check` passed.
- `nix run nixpkgs#nixos-rebuild -- build-vm --flake .#ff-nixos-replica-vm` succeeded.
- VM launched with `./scripts/run-vm-nested.sh` and was reachable on SSH `localhost:2222`.
- Inside-VM smoke test passed:
  - `nixos-version` returned `26.05.20260611.a037402 (Yarara)`
  - `podman --version` returned `podman version 5.8.2`
  - `tailscale --version` returned `1.98.2`
- VM shut down cleanly via QEMU monitor socket.

### Evidence
- `Evidence/004-2026-06-20-shareable-nixos-edition-reframe/preflight.md`
- `Evidence/004-2026-06-20-shareable-nixos-edition-reframe/branch-integration.md`
- `Evidence/004-2026-06-20-shareable-nixos-edition-reframe/product-reframe.md`
- `Evidence/004-2026-06-20-shareable-nixos-edition-reframe/docs-summary.md`
- `Evidence/004-2026-06-20-shareable-nixos-edition-reframe/build-summary.md`
- `Evidence/004-2026-06-20-shareable-nixos-edition-reframe/build-log.txt`
- `Evidence/004-2026-06-20-shareable-nixos-edition-reframe/flake-check-log.txt`
- `Evidence/004-2026-06-20-shareable-nixos-edition-reframe/vm-smoke-proof.md`
- `Evidence/004-2026-06-20-shareable-nixos-edition-reframe/vm-console.log`
- `Evidence/004-2026-06-20-shareable-nixos-edition-reframe/shareability-matrix-summary.md`
- `Evidence/004-2026-06-20-shareable-nixos-edition-reframe/final-status.md`
- `docs/EVIDENCE_LOG.md` entry `EV-2026-06-20-004`

### Deliberately not added
- New secrets, SSH keys, API tokens, browser profiles, cookies, Tailscale state, `.env` files, or private credentials.
- Bare-metal activation steps or `ff-baremetal` changes.
- `nixos-anywhere` deployment wiring.
- Proprietary AI CLI installers.

### Risks / Honest notes
- Gaming/GPU validation remains partial.
- Flathub remote is not pre-configured.
- Proprietary AI CLIs require manual install/auth.
- Backup/rollback and NixOS installation media are still undefined.
- Bare-metal activation remains guarded.

### Next recommended action
- Merge `bl013-shareable-nixos-edition-reframe` into `main` and push.
- Pick up [BL-009] gaming/media shareability cleanup or [BL-014] backup/rollback planning.

## 2026-06-20 - BL-015: Shareable NixOS Edition Value Foundation

**Type:** implementation
**Status:** COMPLETE (foundation only; larger features documented/queued)
**Git Head:** 4e74aaa15ee4f2dc29ad2479e5347a04e515607b
**Worktree:** dirty during implementation, clean after final commit

### What changed
- Expanded `BACKLOG.md` with all 17 identified value features as explicit items BL-016 through BL-032.
- Updated `NEXT_ACTIONS.md` to make BL-015 the active P0 slice.
- Implemented the `scripts/bin/` command suite:
  - `lennert-system-about` — system summary with `--help` and `--json`
  - `lennert-doctor` — health check with OK/WARN/MANUAL/BLOCKED/SKIP labels
  - `lennert-hw-scan` — non-secret hardware scan with `--json`
  - `lennert-first-run` — guided setup wizard with `--dry-run`
- Added NixOS module `modules/lennert-cli/default.nix` to install the command suite into the VM.
- Added role profile foundation `modules/profiles/default.nix` with `developer` and `homelab-admin` package groupings; other profiles are stubs.
- Wired both modules into `hosts/ff-nixos-replica-vm/default.nix` with `lennertnixos.profile = "daily-desktop"`.
- Added Makefile safety guardrails:
  - `make switch`, `make install-baremetal`, `make format-disk` refuse by default
  - Require `.human-approved-baremetal` before printing next steps
  - Dangerous targets still do not perform destructive actions even with approval file
- Added local docs portal foundation: `scripts/serve-docs.py` and `make docs-portal` on `127.0.0.1:8088`.
- Added VM smoke test foundation: `scripts/test-vm-smoke.sh` and `make test-vm-smoke`.
- Added supporting docs:
  - `docs/PROFILES.md`
  - `docs/BACKUP_AND_ROLLBACK.md`
  - `docs/SECRET_ONBOARDING.md`
  - `docs/DATA_SYNC_AND_FILES.md`
  - `docs/TRAINER_MODE.md`
  - `docs/HOMELAB_ADMIN_MODE.md`
  - `docs/AI_WORKSTATION_MODE.md`
  - `docs/ACCESSIBILITY.md`
  - `docs/COMMANDS.md`
  - `docs/TESTING.md`
  - `docs/LOCAL_DOCS_PORTAL.md`
- Updated `README.md` with command suite and docs portal sections.
- Updated StateDD files: `STATUS.md`, `PROJECT_STATE.yaml`, `PROJECT_DNA.yaml`, `PROJECT_ADAPTER.yaml`.
- Created `docs/superpowers/plans/2026-06-20-shareable-edition-value-foundation.md`.
- Created `Evidence/005-2026-06-20-shareable-edition-value-foundation/` evidence files.

### Verification
- `python3 scripts/check_state_docs.py --bootstrap-gate` passed.
- `nix flake check` passed.
- `nix run nixpkgs#nixos-rebuild -- build-vm --flake .#ff-nixos-replica-vm` succeeded.
- `make test-vm-smoke` passed (21 checks, 0 failures).
- `make switch`, `make install-baremetal`, `make format-disk` refused by default.
- VM launched with `./scripts/run-vm-ssh.sh`, reached on SSH `localhost:2222`.
- Inside-VM checks passed:
  - `lennert-system-about` showed correct product name, NixOS version, hostname, and profile.
  - `lennert-doctor --json` reported expected statuses.
  - `lennert-hw-scan --json` produced valid JSON hardware facts.
  - `lennert-first-run --dry-run` printed the wizard steps.
- VM powered off cleanly; no stray QEMU processes remain.

### Evidence
- `Evidence/005-2026-06-20-shareable-edition-value-foundation/preflight.md`
- `Evidence/005-2026-06-20-shareable-edition-value-foundation/backlog-expansion.md`
- `Evidence/005-2026-06-20-shareable-edition-value-foundation/command-suite-proof.md`
- `Evidence/005-2026-06-20-shareable-edition-value-foundation/safety-guardrails-proof.md`
- `Evidence/005-2026-06-20-shareable-edition-value-foundation/first-run-proof.md`
- `Evidence/005-2026-06-20-shareable-edition-value-foundation/doctor-hwscan-proof.md`
- `Evidence/005-2026-06-20-shareable-edition-value-foundation/docs-portal-proof.md`
- `Evidence/005-2026-06-20-shareable-edition-value-foundation/profiles-proof.md`
- `Evidence/005-2026-06-20-shareable-edition-value-foundation/vm-smoke-proof.md`
- `Evidence/005-2026-06-20-shareable-edition-value-foundation/build-summary.md`
- `Evidence/005-2026-06-20-shareable-edition-value-foundation/test-summary.md`
- `Evidence/005-2026-06-20-shareable-edition-value-foundation/final-status.md`
- `docs/EVIDENCE_LOG.md` entry `EV-2026-06-20-005`

### Deliberately not added
- New secrets, SSH keys, API tokens, browser profiles, cookies, Tailscale state, `.env` files, or private credentials.
- Bare-metal activation steps or `ff-baremetal` changes.
- `nixos-anywhere` deployment wiring.
- Proprietary AI CLI installers.
- Full backup/restore implementation (only docs and doctor status check).
- Full role profiles for AI workstation, trainer, gaming-media (stubs only).
- Full accessibility options (documented, not configured).

### Risks / Honest notes
- The `lennert-cli` module assumes `/etc/nixos` or the repo root is discoverable; on a non-NixOS host some checks are SKIP.
- The VM does not copy the flake into `/etc/nixos`, so `lennert-doctor` reports SKIP for flake health inside the VM.
- Gaming/GPU validation remains partial.
- Flathub remote is not pre-configured.
- Backup target and restore procedure are documented but not yet implemented.
- Bare-metal activation remains guarded.

### Next recommended action
- Pick up [BL-016] backup/restore drill, [BL-017] update/maintenance workflow, or [BL-018] automated VM test suite.
- Consider switching the repo from `bootstrap` to `operating` mode once the CTO lane agrees the foundation is stable.

## 2026-06-20 - BL-016/017/018: Backup, Update, and Automated VM Reliability Foundation

**Type:** implementation
**Status:** COMPLETE (foundation only)
**Git Head:** ad532f51d72d3df3e12c6a4f96cda29ccfbdba11
**Worktree:** dirty (new modules, scripts, docs, evidence, StateDD updates)

### What changed
- Reconciled BL-015 final HEAD contradiction:
  - Verified local and origin `main` are both at `c09dfb2e6bed6df98b3e6219a3b8cb2cff1e76da`.
  - Updated `PROJECT_STATE.yaml` and `Evidence/005-.../final-status.md` to the true HEAD.
  - Created `Evidence/006-2026-06-20-backup-update-vm-reliability/preflight.md` and `head-reconciliation.md`.
- Implemented BL-016 backup/restore drill foundation:
  - Added `modules/backup/default.nix` installing restic.
  - Added `scripts/bin/lennert-backup-status` and `scripts/bin/lennert-backup-demo`.
  - Updated `lennert-doctor` to report honest backup status.
  - Rewrote `docs/BACKUP_AND_ROLLBACK.md` with chosen tool, restore drill, real target options, and rollback notes.
- Implemented BL-017 safe update/maintenance workflow:
  - Added Makefile targets: `update-lock`, `update-check`, `update-build-vm`, `update-test-vm`, `update-promote`.
  - Created `docs/UPDATE_AND_MAINTENANCE.md`.
  - Added a maintenance section to `README.md`.
- Implemented BL-018 automated VM test suite expansion:
  - Added `scripts/test-vm-boot.sh` with bounded SSH readiness wait, inside-VM checks, monitor-based shutdown, and cleanup trap.
  - Added Makefile targets: `test-fast`, `test-vm-boot`, `test-all`.
  - Updated `docs/TESTING.md`.
- Updated command suite integration (Workstream E):
  - `lennert-system-about` mentions backup/update/test commands.
  - `lennert-doctor` includes backup restore-drill status, update workflow availability, and VM boot test availability.
  - `lennert-first-run` points users to backup setup, update workflow, docs portal, and test commands.
- Updated StateDD: `STATUS.md`, `PROJECT_STATE.yaml`, `PROJECT_DNA.yaml`, `PROJECT_ADAPTER.yaml`, `NEXT_ACTIONS.md`, `BACKLOG.md`.

### Verification
- `python3 scripts/check_state_docs.py --bootstrap-gate` — PASSED.
- `nix flake check` — PASSED.
- `nix run nixpkgs#nixos-rebuild -- build-vm --flake .#ff-nixos-replica-vm` — PASSED.
- `make test-vm-smoke` / `make test-fast` — PASSED (21/21).
- `make test-vm-boot` — PASSED (9/9).
- `make test-all` — PASSED (30/30).
- `make update-check` — PASSED.
- `make update-build-vm` — PASSED.
- `make update-promote` — Printed checklist, did not push.
- `lennert-backup-demo` local restore drill — PASSED (matched) on host and inside VM.
- Host command suite smoke — PASSED.
- Inside-VM command suite proof via `make test-vm-boot` — PASSED.

### Evidence
- `Evidence/006-2026-06-20-backup-update-vm-reliability/preflight.md`
- `Evidence/006-2026-06-20-backup-update-vm-reliability/head-reconciliation.md`
- `Evidence/006-2026-06-20-backup-update-vm-reliability/backup-restore-proof.md`
- `Evidence/006-2026-06-20-backup-update-vm-reliability/update-workflow-proof.md`
- `Evidence/006-2026-06-20-backup-update-vm-reliability/vm-boot-test-proof.md`
- `Evidence/006-2026-06-20-backup-update-vm-reliability/command-suite-proof.md`
- `Evidence/006-2026-06-20-backup-update-vm-reliability/build-summary.md`
- `Evidence/006-2026-06-20-backup-update-vm-reliability/test-summary.md`
- `Evidence/006-2026-06-20-backup-update-vm-reliability/docs-summary.md`
- `Evidence/006-2026-06-20-backup-update-vm-reliability/final-status.md`
- Inside-VM captured outputs: `vm-*.txt`, `vm-*.json`.

### Deliberately not added
- New secrets, SSH keys, API tokens, browser profiles, cookies, Tailscale state, `.env` files, or private credentials.
- Bare-metal activation steps or `ff-baremetal` changes.
- `nixos-anywhere` deployment wiring.
- Real external backup target (only local restore drill is proven).

### Risks / Honest notes
- Real backup target and schedule are manual follow-up work.
- Gaming/GPU validation remains partial.
- Flathub remote is not pre-configured.
- Bare-metal activation remains guarded.

### Next recommended action
- Switch repo from `bootstrap` to `operating` mode once the CTO lane agrees the foundation is stable.
- Pick up BL-019 role-based profiles or BL-022 try-it/release path.

## 2026-06-23 — State-hygiene closure for BL-016/017/018

### What changed
- Verified the BL-016/017/018 slice is already committed and pushed:
  - Local `main` HEAD: `103defc7f7a002c5e2ba817dab5882bfc1cefd7b`
  - `origin/main` HEAD: `103defc7f7a002c5e2ba817dab5882bfc1cefd7b`
  - Worktree clean.
- Updated `STATUS.md` to reflect closure completion and set next priority to BL-019.
- Updated `NEXT_ACTIONS.md` to retire the closure item and activate BL-019.
- Updated `PROJECT_STATE.yaml` HEAD and runtime identity to match the committed state.

### What was directly verified
- `git status --porcelain` returned empty.
- `git rev-parse HEAD` == `git rev-parse origin/main`.

### What remains partial or risky
- No new code changes were introduced; this is a pure state-hygiene update.
- BL-019 role-based profiles is the next active item and is non-trivial.

### Next recommended action
- Obtain CTO-lane guidance or an explicit go-ahead before starting BL-019.

## 2026-06-24 — BL-019 role-based profiles and fresh host discovery

### What changed
- Refreshed the Fedora host inventory with read-only discovery:
  - Captured OS, kernel, session, hardware, GPU, dev runtimes, containers, Tailscale,
    Flatpak apps, gaming stack, shell ergonomics, and drift vs old assumptions.
  - Evidence folder: `Evidence/007-2026-06-23-bl019-role-based-profiles/`.
  - Updated `PROJECT_STATE.yaml` environment section with fresh data.
- Implemented composable role-based profiles:
  - `modules/profiles/default.nix` defines eight profile options.
  - `modules/profiles/{base,desktop,developer,ai-workstation,trainer,homelab-admin,gaming-media,vm-kvm-parity}.nix`
    implement the per-profile package and service additions.
  - Capability modules (`modules/desktop/gnome.nix`, `modules/devtools/common.nix`,
    `modules/devtools/agents.nix`, `modules/gaming/default.nix`,
    `modules/virtualization/kvm.nix`) are now gated by profile options.
  - `hosts/ff-nixos-replica-vm/default.nix` enables `base`, `desktop`, `developer`,
    `gaming-media`, and `vm-kvm-parity`.
- Added `scripts/bootstrap.sh` for cross-platform contributor onboarding with
  `--help`, `--dry-run`, platform detection, explicit confirmation, and manual
  prerequisite explanations.
- Updated `docs/PROFILES.md` with the new profile matrix, usage, consent notes,
  and KVM testing instructions.
- Updated `STATUS.md`, `NEXT_ACTIONS.md`, `BACKLOG.md`, and `PROJECT_STATE.yaml`.

### What was directly verified
- `python3 scripts/check_state_docs.py --bootstrap-gate` — PASSED.
- `nix flake check` — PASSED.
- `make test-fast` — PASSED (21/21).
- `make build-vm` — PASSED; VM runner built at `./result/bin/run-ff-nixos-replica-vm-vm`.
- `make test-vm-boot` — PASSED (9/9); VM booted, SSH checks passed, shut down cleanly.
- `git status --porcelain` empty after work.

### Evidence
- `Evidence/007-2026-06-23-bl019-role-based-profiles/`
  - `discovery-summary.md`
  - `discovery-transcript.txt`
  - `check-state-docs.txt`
  - `nix-flake-check.txt`
  - `test-fast.txt`
  - `test-vm-boot.txt`

### What remains partial or risky
- Gaming/GPU/Proton performance cannot be validated in KVM without passthrough.
- Proprietary AI CLIs require manual install/auth and are not packaged.
- Ollama service is enabled but model downloads are on-demand and large.
- Real backup target and Tailscale tailnet membership remain manual follow-up.
- `ai-workstation`, `trainer`, and `homelab-admin` profiles are implemented but
  will benefit from future dedicated slices.

### Next recommended action
- Decide with the CTO lane whether to switch repo from `bootstrap` to `operating` mode.
- Pick up BL-020 first-run setup wizard or BL-022 try-it/release path next.

## 2026-07-14 — Stateware public terminology migration

- Adopted Stateware, State-Centric Engineering, and StateSpec in current public
  documentation, generated template prose, command output, and validation tests.
- Preserved `statedd-*` version strings, script filenames, module paths, schema
  identifiers, and historical evidence as compatibility identifiers.
- Added ADR 0003 to make the public-versus-machine naming boundary explicit.
- Did not inspect or modify the private `/home/ff/Home` instance.
