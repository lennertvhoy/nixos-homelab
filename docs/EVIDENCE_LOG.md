# EVIDENCE_LOG.md

**Purpose:** Structured ledger of proof artifacts for user-facing claims.

## Entry Format

```yaml
- ID: EV-YYYY-MM-DD-001
  File: /absolute/path/to/artifact.png
  Title: short description
  Source/System: browser | api | test | log | screenshot
  Route/Page: optional route or URL
  Action: what was done
  Shows:
    - visible fact 1
    - visible fact 2
  Proves:
    - why the artifact matters
  Type: source-data | chatbot | gap | integration | docs-render-verification
  as_of: 2026-03-18T18:00:00+01:00
  Notes: optional context
```

## Guidance

- Link evidence to the specific claim it supports.
- Prefer durable artifact paths.
- Place saved artifacts under `Evidence/<next-number>-<date>-<slug>/` at the
  project root.
- Add timestamps for anything that may become stale.

## EV-2026-06-19-001: Fedora Workstation baseline captured during bootstrap

- ID: EV-2026-06-19-001
- File: PROJECT_STATE.yaml
- File: docs/EVIDENCE_LOG.md
- Title: Initial host baseline for NixOS migration captured from the source host
- Source/System: shell
- Action: Ran `uname -a`, read `/etc/os-release`, `flatpak list`, and `rpm -qa` on the current host
- Shows:
  - Host runs Fedora Linux 44 Workstation Edition with kernel 7.0.12-201.fc44.x86_64
  - GNOME Shell 50.2 on Wayland with 2560x1440 display at 1.25 scale
  - 3708 RPM packages installed, including Mesa, Podman, GNOME stack, Steam devices
  - 35 Flatpak apps installed, including Heroic, Lutris, Bottles, emulators, Obsidian
  - Nix tooling is not installed
- Proves:
  - The bootstrap baseline is grounded in directly observed host state
  - The migration backlog can be sized against real package and app inventory
- Type: source-data
- as_of: 2026-06-19T23:30:00+02:00
- Notes: |
    This is a planning-phase artifact. Before any NixOS build is accepted,
    runtime identity must be proven for the built system (VM or physical host).

## EV-2026-06-19-002: Base NixOS 26.05 KVM VM booted to GNOME login screen

- ID: EV-2026-06-19-002
- File: Evidence/2026-06-19-nixos-base-vm-boot/gnome-desktop.png
- Title: Base NixOS 26.05 KVM VM booted to GNOME login screen
- Source/System: qemu screendump
- Action: Built ff-nixos-replica-vm with nixos-rebuild build-vm, started it with QEMU VNC + monitor, and captured screendump
- Shows:
  - NixOS 26.05 VM boots successfully
  - GNOME display manager (GDM) is running
  - User `ff` is presented on the login screen
  - NixOS logo is visible on the login screen
- Proves:
  - The flake skeleton produces a bootable NixOS system
  - BL-004 base bootable VM milestone is achieved
- Type: integration
- as_of: 2026-06-20T00:09:00+02:00
- Notes: |
    Screenshot captured via QEMU monitor `screendump` command. The VM was run
    with `-vnc :1` and no physical display. The user `ff` can log in with the
    initial password `changeme` configured in the host expression.

## EV-2026-06-20-001: NixOS KVM replica with desktop/dev parity booted and logged in

- ID: EV-2026-06-20-001
- File: Evidence/001-2026-06-20-bl005-desktop-dev-parity/gdm-login.png
- File: Evidence/001-2026-06-20-bl005-desktop-dev-parity/desktop.png
- File: Evidence/001-2026-06-20-bl005-desktop-dev-parity/terminal4.png
- File: Evidence/001-2026-06-20-bl005-desktop-dev-parity/terminal-version2.png
- Title: NixOS 26.05 KVM replica with desktop/dev parity booted, logged in, and running Ghostty
- Source/System: qemu screendump
- Action: Rebuilt ff-nixos-replica-vm with BL-005 parity, started it with QEMU VNC + monitor, logged in as ff, opened Ghostty, and ran nixos-version
- Shows:
  - GDM login screen for user `ff` with dark theme
  - Logged-in GNOME desktop showing the NixOS 26.05 (Yarara) welcome dialog
  - Ghostty terminal open on the desktop with starship prompt
  - `nixos-version` returns `26.05.20260611.a037402 (Yarara)`
- Proves:
  - The flake builds a bootable NixOS VM with desktop/dev parity
  - BL-005 desktop/dev parity milestone is achieved
  - User can log in and use a terminal on the replica
- Type: integration
- as_of: 2026-06-20T14:07:00+02:00
- Notes: |
    Evidence captured via QEMU monitor `screendump` and converted from PPM to
    PNG. The VM was run headless with `-vnc :1`. A Fedora host inventory note
    (no secrets) is included in the same evidence folder.

## EV-2026-06-20-002: NixOS KVM replica with nested virtualization parity

- ID: EV-2026-06-20-002
- File: Evidence/002-2026-06-20-bl006-nested-virtualization-parity/vm-login.png
- File: Evidence/002-2026-06-20-bl006-nested-virtualization-parity/nested-virt-proof.md
- File: Evidence/002-2026-06-20-bl006-nested-virtualization-parity/host-preflight.md
- File: Evidence/002-2026-06-20-bl006-nested-virtualization-parity/build-summary.md
- Title: NixOS 26.05 KVM replica with working nested KVM inside the guest
- Source/System: qemu screendump / ssh
- Action: Rebuilt ff-nixos-replica-vm with BL-006 virtualization config, booted it with `-cpu host`, logged in via GDM/SSH, and ran inside-VM virtualization proofs including a nested Alpine VM boot
- Shows:
  - GDM login screen for user `ff`
  - `/dev/kvm` exists and is accessible inside the replica
  - `kvm_amd` loaded with `nested=1`
  - `libvirtd` active, `virsh` 12.2.0, `qemu-system-x86_64` 10.2.2
  - `virt-host-validate` reports QEMU hardware virtualization PASS
  - A nested Alpine Linux VM boots under `-enable-kvm` inside the replica
- Proves:
  - The flake builds a NixOS VM with a usable virtualization stack
  - Nested KVM acceleration is achievable inside the replica when launched with CPU host-passthrough
  - BL-006 virtualization/nested virtualization parity milestone is achieved
- Type: integration
- as_of: 2026-06-20T15:05:00+02:00
- Notes: |
    The replica VM was launched with `QEMU_OPTS="-cpu host"` because the default
    `build-vm` runner uses `-cpu max`, which does not expose nested virt
    extensions. The VM is left running on VNC :1 and SSH localhost:2222 for
    human review.

## EV-2026-06-20-003: NixOS KVM replica functional parity sprint (BL-007 through BL-012)

- ID: EV-2026-06-20-003
- File: Evidence/003-2026-06-20-kvm-functional-parity-sprint/vm-proof.png
- File: Evidence/003-2026-06-20-kvm-functional-parity-sprint/containers-proof.md
- File: Evidence/003-2026-06-20-kvm-functional-parity-sprint/remote-proof.md
- File: Evidence/003-2026-06-20-kvm-functional-parity-sprint/gaming-media-proof.md
- File: Evidence/003-2026-06-20-kvm-functional-parity-sprint/agent-tooling-proof.md
- File: Evidence/003-2026-06-20-kvm-functional-parity-sprint/launch-scripts-proof.md
- File: Evidence/003-2026-06-20-kvm-functional-parity-sprint/parity-matrix-summary.md
- File: Evidence/003-2026-06-20-kvm-functional-parity-sprint/final-status.md
- Title: NixOS 26.05 KVM replica with containers, remote access, gaming/media baseline, agent tooling, launch scripts, and parity dashboard
- Source/System: qemu screendump / ssh
- Action: Rebuilt ff-nixos-replica-vm with BL-007 through BL-012 modules, booted it with `./scripts/run-vm-nested.sh`, logged in via SSH, and ran inside-VM verification for each workstream.
- Shows:
  - GDM login screen for user `ff` with the NixOS logo.
  - Rootless Podman works; Docker alias works; bind mounts, published ports, and podman-compose work.
  - Tailscale daemon is active and firewall rules are configured; the node is logged out pending human auth.
  - Steam, Flatpak, and VLC packages are installed; GPU diagnostics are present but not meaningfully testable inside KVM.
  - Node.js, npm, Python 3, git, GitHub CLI, and Rust are installed.
  - Reproducible launch scripts for desktop, nested-virt, SSH-only, and headless modes exist and work.
  - The parity matrix clearly shows that bare-metal migration is still blocked.
- Proves:
  - The flake builds a NixOS VM with a broad daily-driver functional parity baseline.
  - BL-007, BL-011, and BL-012 are proven in the KVM replica.
  - BL-008, BL-009, and BL-010 are partially complete and require manual auth or bare-metal validation.
- Type: integration
- as_of: 2026-06-20T21:35:00+02:00
- Notes: |
    The replica VM was launched with `./scripts/run-vm-nested.sh`, which exports
    `QEMU_OPTS="-cpu host"` for nested-virt reproducibility. The VM is left running
    on VNC :1 and SSH localhost:2222 for human review. No secrets or host credentials
    were copied.

## EV-2026-06-20-005: BL-015 Shareable NixOS Edition Value Foundation

- ID: EV-2026-06-20-005
- File: Evidence/005-2026-06-20-shareable-edition-value-foundation/command-suite-proof.md
- File: Evidence/005-2026-06-20-shareable-edition-value-foundation/safety-guardrails-proof.md
- File: Evidence/005-2026-06-20-shareable-edition-value-foundation/first-run-proof.md
- File: Evidence/005-2026-06-20-shareable-edition-value-foundation/doctor-hwscan-proof.md
- File: Evidence/005-2026-06-20-shareable-edition-value-foundation/docs-portal-proof.md
- File: Evidence/005-2026-06-20-shareable-edition-value-foundation/profiles-proof.md
- File: Evidence/005-2026-06-20-shareable-edition-value-foundation/vm-smoke-proof.md
- File: Evidence/005-2026-06-20-shareable-edition-value-foundation/build-summary.md
- File: Evidence/005-2026-06-20-shareable-edition-value-foundation/test-summary.md
- File: Evidence/005-2026-06-20-shareable-edition-value-foundation/final-status.md
- Title: BL-015 Value Foundation — command suite, guardrails, docs portal, profiles, and supporting docs
- Source/System: shell / ssh / test
- Action: Expanded backlog with 17 value features, implemented command suite, added NixOS modules, Makefile guardrails, docs portal, VM test foundation, and supporting docs; rebuilt VM and ran inside-VM checks.
- Shows:
  - All 17 value features are tracked in BACKLOG.md as BL-016 through BL-032.
  - `lennert-system-about`, `lennert-doctor`, `lennert-hw-scan`, and `lennert-first-run` exist and work inside the VM.
  - `make switch`, `make install-baremetal`, and `make format-disk` refuse by default.
  - `make test-vm-smoke` passes 21 host-side checks.
  - The VM rebuilds and boots with the new modules.
- Proves:
  - The shareable NixOS Edition now has a useful command suite and safety guardrails.
  - Role profile foundation is real and does not break the build.
  - Local docs portal and VM test foundation are in place.
- Type: integration
- as_of: 2026-06-20T22:30:00+02:00
- Notes: |
    Evidence folder limited to 12 files. No secrets, SSH keys, API tokens, browser
    profiles, cookies, Tailscale state, .env files, or private credentials were
    copied. Bare-metal activation remains guarded.

## EV-2026-06-20-004: Product reframe to shareable NixOS Edition foundation

- ID: EV-2026-06-20-004
- File: Evidence/004-2026-06-20-shareable-nixos-edition-reframe/preflight.md
- File: Evidence/004-2026-06-20-shareable-nixos-edition-reframe/branch-integration.md
- File: Evidence/004-2026-06-20-shareable-nixos-edition-reframe/product-reframe.md
- File: Evidence/004-2026-06-20-shareable-nixos-edition-reframe/docs-summary.md
- File: Evidence/004-2026-06-20-shareable-nixos-edition-reframe/build-summary.md
- File: Evidence/004-2026-06-20-shareable-nixos-edition-reframe/build-log.txt
- File: Evidence/004-2026-06-20-shareable-nixos-edition-reframe/vm-smoke-proof.md
- File: Evidence/004-2026-06-20-shareable-nixos-edition-reframe/shareability-matrix-summary.md
- File: Evidence/004-2026-06-20-shareable-nixos-edition-reframe/final-status.md
- Title: Project reframed from KVM functional parity to shareable NixOS Edition foundation
- Source/System: git / shell / ssh
- Action: Merged BL-007 to BL-012 sprint branch into main, created reframe branch, rewrote README and product docs, updated StateDD files, added Makefile, rebuilt VM, and ran smoke tests.
- Shows:
  - Product framing now describes a shareable NixOS Edition, not a migration candidate.
  - README answers the 12 required questions for new users.
  - docs/PRODUCT_VISION.md, docs/SHAREABILITY_MATRIX.md, docs/SECRETS_AND_PERSONAL_STATE.md, and docs/TRY_IT_IN_KVM.md exist.
  - BL-007 to BL-012 implementation is preserved in main and on the reframe branch.
  - VM builds, boots, and passes SSH/container/version smoke tests.
- Proves:
  - The repository can be shared publicly without private credentials.
  - The shareable/partial/private/guarded boundary is documented.
  - The previous sprint's technical work was not lost.
- Type: docs-render-verification
- as_of: 2026-06-20T22:30:00+02:00
- Notes: |
    Evidence folder limited to 10 files. No secrets, SSH keys, API tokens, browser
    profiles, cookies, Tailscale state, .env files, or private credentials were
    copied. Bare-metal activation remains guarded.

## EV-2026-06-20-006: BL-016/017/018 Backup, Update, and Automated VM Reliability Foundation

- ID: EV-2026-06-20-006
- File: Evidence/006-2026-06-20-backup-update-vm-reliability/preflight.md
- File: Evidence/006-2026-06-20-backup-update-vm-reliability/head-reconciliation.md
- File: Evidence/006-2026-06-20-backup-update-vm-reliability/backup-restore-proof.md
- File: Evidence/006-2026-06-20-backup-update-vm-reliability/update-workflow-proof.md
- File: Evidence/006-2026-06-20-backup-update-vm-reliability/vm-boot-test-proof.md
- File: Evidence/006-2026-06-20-backup-update-vm-reliability/command-suite-proof.md
- File: Evidence/006-2026-06-20-backup-update-vm-reliability/build-summary.md
- File: Evidence/006-2026-06-20-backup-update-vm-reliability/test-summary.md
- File: Evidence/006-2026-06-20-backup-update-vm-reliability/docs-summary.md
- File: Evidence/006-2026-06-20-backup-update-vm-reliability/final-status.md
- Title: BL-016/017/018 Backup, update, and automated VM boot reliability foundation
- Source/System: shell / ssh / test
- Action: Reconciled BL-015 HEAD, implemented backup/restic drill, safe update workflow, and automated VM boot test; rebuilt VM; ran host and inside-VM verification; updated StateDD and evidence.
- Shows:
  - `lennert-backup-demo` proves a local restic backup/restore round-trip on the host and inside the VM.
  - `lennert-backup-status` reports honest `OK`/`WARN`/`BLOCKED` states.
  - `make update-check`, `make update-build-vm`, and `make update-promote` form a guarded update workflow.
  - `make test-all` passes 30/30 checks (21 host smoke + 9 VM boot).
  - Inside-VM `lennert-doctor --json` reports the update workflow and VM boot test as available.
  - `docs/BACKUP_AND_ROLLBACK.md`, `docs/UPDATE_AND_MAINTENANCE.md`, and `docs/TESTING.md` are updated.
- Proves:
  - The shareable NixOS Edition has a backup/restore drill foundation.
  - A documented, safe update/maintenance workflow exists.
  - Automated VM boot regression testing is operational.
  - BL-016, BL-017, and BL-018 foundation milestones are achieved.
- Type: integration
- as_of: 2026-06-20T23:10:00+02:00
- Notes: |
    Real external backup target and schedule are not configured; local restore drill only.
    No secrets, SSH keys, API tokens, browser profiles, cookies, Tailscale state, .env files,
    or private credentials were copied. Bare-metal activation remains guarded.

## EV-2026-06-27-001: BL-020 first-run wizard verified inside the NixOS KVM replica

- ID: EV-2026-06-27-001
- File: Evidence/008-2026-06-27-bl020-first-run-wizard/first-run-proof.md
- File: Evidence/008-2026-06-27-bl020-first-run-wizard/vm-first-run-dry-run-head.log
- File: Evidence/008-2026-06-27-bl020-first-run-wizard/test-vm-boot-console.log
- Title: BL-020 first-run setup wizard runs without errors inside ff-nixos-replica-vm
- Source/System: test / ssh
- Action: Ran `make test-fast` and `make test-vm-boot`; inside the VM, executed `lennert-first-run --dry-run`
- Shows:
  - `make test-fast` passed 21/21 host-side checks
  - `make test-vm-boot` passed 9/9 inside-VM checks
  - `lennert-first-run --dry-run` executes inside the VM and prints all onboarding steps
  - Onboarding covers timezone/keyboard/language, Git identity, GitHub CLI auth, Tailscale auth, Flathub setup, SSH keys, browser profiles, and AI CLI auth notes
  - No secrets are collected or stored by the wizard
- Proves:
  - BL-020 exit criteria are met
  - The first-run wizard is safe to run and does not touch secrets
- Type: integration
- as_of: 2026-06-27T11:30:00+00:00
- Notes: |
    The VM was built from the flake and shut down cleanly after the test.
    No stray QEMU processes remain.

## EV-2026-06-27-002: Persistent libvirt/virt-manager test VM created from repo scripts

- ID: EV-2026-06-27-002
- File: Evidence/009-2026-06-27-persistent-virt-manager-vm/persistent-vm-proof.md
- File: Evidence/009-2026-06-27-persistent-virt-manager-vm/persistent-vm-status.txt
- File: Evidence/009-2026-06-27-persistent-virt-manager-vm/virsh-list-all.txt
- File: Evidence/009-2026-06-27-persistent-virt-manager-vm/persistent-vm-nixos-version.txt
- File: Evidence/009-2026-06-27-persistent-virt-manager-vm/persistent-vm-first-run.txt
- Title: Persistent libvirt domain ff-nixos-replica-vm-persistent boots and exposes SSH
- Source/System: libvirt / ssh
- Action: Ran `scripts/vm-persistent-create.sh --force`, `scripts/vm-persistent-status.sh`, and SSH'd into the VM
- Shows:
  - Domain `ff-nixos-replica-vm-persistent` is defined and running
  - Persistent qcow2 disk is at `~/.local/share/libvirt/images/ff-nixos-replica-vm-persistent.qcow2`
  - SPICE display is available on `127.0.0.1:5900`
  - SSH works on `localhost:2223`
  - `nixos-version` returns `26.05.20260611.a037402 (Yarara)`
  - `lennert-first-run --dry-run` runs without errors inside the VM
- Proves:
  - BL-020.5 persistent VM slice is complete
  - The VM is reproducibly created from repo scripts, not a hand-built snowflake
- Type: integration
- as_of: 2026-06-27T12:20:00+00:00
- Notes: |
    The delete script only targets the expected domain/disk and requires confirmation.
    The ephemeral automated VM boot test (`make test-vm-boot`) remains unchanged and uses port 2222.

## EV-2026-06-27-003: BL-021 doctor health-check command verified

- ID: EV-2026-06-27-003
- File: Evidence/009-2026-06-27-bl021-doctor-health-check/doctor-proof.md
- File: Evidence/009-2026-06-27-bl021-doctor-health-check/persistent-vm-doctor.json
- File: Evidence/009-2026-06-27-bl021-doctor-health-check/host-doctor.json
- Title: lennert-doctor reports OK/WARN/MANUAL/BLOCKED/SKIP for every documented area
- Source/System: shell / ssh
- Action: Ran `lennert-doctor --json` inside the persistent VM and on the Fedora host
- Shows:
  - JSON output includes `vm_mode` distinguishing `persistent-libvirt` and `bare-metal`
  - Inside the VM: hostname is `ff-nixos-replica-vm`, required commands available, container stack ready
  - Inside the VM: `VM/KVM readiness` reports `/dev/kvm missing inside VM` (expected without nested virt)
  - Inside the VM: `first-run onboarding` reports MANUAL items (ssh key missing, gh not authed, flathub missing)
  - Inside the VM: `safety guardrails` reports BLOCKED (no approval file)
  - On the host: `flake health` OK, `StateDD consistency` OK, `persistent VM` OK
- Proves:
  - BL-021 exit criteria are met
  - The doctor command is the central health model that later features can reuse
- Type: integration
- as_of: 2026-06-27T12:25:00+00:00
- Notes: |
    All validation commands passed: make test-fast (34/34), make test-vm-boot (9/9),
    nix flake check --no-build, and check_state_docs.py --bootstrap-gate.

## EV-2026-06-27-004: BL-021B / BL-020.6 persistent VM manual UX smoke test and clock/time-sync check

- ID: EV-2026-06-27-004
- File: Evidence/009-2026-06-27-persistent-virt-manager-vm/persistent-vm-proof.md
- File: Evidence/009-2026-06-27-persistent-virt-manager-vm/persistent-vm-gdm.png
- File: Evidence/009-2026-06-27-persistent-virt-manager-vm/persistent-vm-desktop.png
- File: Evidence/009-2026-06-27-persistent-virt-manager-vm/persistent-vm-terminal.png
- File: Evidence/009-2026-06-27-persistent-virt-manager-vm/persistent-vm-reboot-gdm.png
- File: Evidence/009-2026-06-27-persistent-virt-manager-vm/persistent-vm-commands.txt
- File: Evidence/009-2026-06-27-bl021-doctor-health-check/doctor-proof.md
- Title: Manual graphical smoke test inside persistent libvirt VM and new lennert-doctor clock/time-sync check
- Source/System: libvirt / qemu screendump / ssh
- Action: Added clock/time-sync check to lennert-doctor; booted ff-nixos-replica-vm-persistent, logged in via GDM, opened Ghostty, ran command suite, rebooted, and verified persistence and correct time
- Shows:
  - GDM login screen for user `ff` with correct current date/time
  - GNOME desktop loads and NixOS welcome tour is visible
  - Ghostty terminal opens with Super+Return and runs `lennert-doctor`, `lennert-doctor --json`, and `lennert-first-run --dry-run`
  - `lennert-doctor` reports a new `clock/time sync` check; inside the VM it is WARN because no NTP daemon is active
  - Reboot marker file survives and `date` shows the current time after reboot
- Proves:
  - BL-021B follow-up complete: doctor now monitors time sync
  - BL-020.6 complete: the persistent VM is usable for manual graphical UX testing
  - The earlier stale-time observation is resolved (guest reads host RTC at boot)
- Type: integration
- as_of: 2026-06-27T14:45:00+00:00
- Notes: |
    The persistent VM has no NTP daemon; time sync is set from host RTC at boot and reported as WARN.
    All validation commands passed fresh in this slice: make test-fast (34/34), make test-vm-boot (9/9),
    nix flake check --no-build, and check_state_docs.py --bootstrap-gate.

## EV-2026-06-27-005: BL-022 try-it / release path and current GDM time verification

- ID: EV-2026-06-27-005
- File: Evidence/010-2026-06-27-bl022-try-it-release-path/gdm-time.png
- File: Evidence/010-2026-06-27-bl022-try-it-release-path/03-time-sync-proof.txt
- File: Evidence/010-2026-06-27-bl022-try-it-release-path/04-doctor-text.txt
- File: Evidence/010-2026-06-27-bl022-try-it-release-path/05-doctor-json.json
- File: Evidence/010-2026-06-27-bl022-try-it-release-path/07-host-release-readiness.txt
- File: Evidence/010-2026-06-27-bl022-try-it-release-path/01-clean-clone-smoke.txt
- Title: BL-022 try-it/release docs, make aliases, doctor release_readiness, and live time-sync proof
- Source/System: libvirt / qemu screendump / ssh / shell
- Action: Added make try-vm-* aliases, hardened lennert-doctor with release_readiness, created release/troubleshooting/backup docs, and verified the persistent VM GDM clock shows the current date/time
- Shows:
  - GDM login screen for user `ff` with current date/time `Jun 27 15:19`
  - `timedatectl status` inside the VM shows correct local time and `NTP service: n/a`
  - `lennert-doctor` inside the VM reports `clock/time sync` WARN with expected detail and `release_readiness: SKIP`
  - `lennert-doctor` on the host reports `release_readiness: PASS`
  - Clean-clone-like smoke test from `/tmp/nixos-homelab-smoke` passes `make test-fast`
- Proves:
  - BL-022 try-it / release path is implemented and documented
  - The earlier `Jun 20 00:09` GDM screenshot is stale evidence, not an active bug
  - An external contributor can follow the README and `docs/TRY_IT_IN_KVM.md` to build and run the VM
- Type: integration / docs-render-verification
- as_of: 2026-06-27T15:40:00+00:00
- Notes: |
    The persistent VM was rebuilt to pick up the new lennert-doctor. The Jun 20 screenshot was stale;
    the guest reads time from the host RTC at boot and current boots show the correct time. A real
    backup target is still not configured; docs/BACKUP_RESTORE.md documents this as a blocker.

## EV-2026-06-27-006: BL-023 hardware compatibility scanner hardening

- ID: EV-2026-06-27-006
- File: Evidence/011-2026-06-27-bl023-hardware-compatibility-scanner/baseline-validation-summary.md
- File: Evidence/011-2026-06-27-bl023-hardware-compatibility-scanner/host-scan-redacted.txt
- File: Evidence/011-2026-06-27-bl023-hardware-compatibility-scanner/host-scan-redacted.json
- File: Evidence/011-2026-06-27-bl023-hardware-compatibility-scanner/vm-scan-redacted.txt
- File: Evidence/011-2026-06-27-bl023-hardware-compatibility-scanner/vm-scan-redacted.json
- File: Evidence/011-2026-06-27-bl023-hardware-compatibility-scanner/redaction-proof.txt
- File: Evidence/011-2026-06-27-bl023-hardware-compatibility-scanner/doctor-integration-proof.txt
- File: Evidence/011-2026-06-27-bl023-hardware-compatibility-scanner/validation-logs.txt
- Title: BL-023 hardware compatibility scanner with stable JSON, redaction, and migration risk classification
- Source/System: shell / ssh / python unittest
- Action: Rewrote lennert-hw-scan in Python 3, added tests and fixtures, integrated with lennert-doctor, updated docs, and ran validation on host and persistent VM
- Shows:
  - Host `lennert-hw-scan` reports `scan_verdict: PASS` with no blockers and redacted output
  - Host `lennert-hw-scan --json` is valid JSON with `schema_version: 1.0.0`
  - Redaction proof confirms no MACs, UUIDs, disk IDs, WWNs, or raw hostname in default output
  - Persistent VM `lennert-hw-scan` reports `scan_verdict: BLOCKED` with expected VM-limited findings
  - `lennert-doctor` on the host reports `hardware compatibility: OK` and `release_readiness: PASS`
  - `scripts/test_hw_scan.py` passes 14/14 parser and redaction tests
- Proves:
  - BL-023 hardware compatibility scanner is implemented, tested, and documented
  - Default output is privacy-safe and redaction is verifiable
  - JSON schema is stable enough for future automation
  - Doctor integration is best-effort and does not make doctor fragile
- Type: integration / tests / docs-render-verification
- as_of: 2026-06-27T17:25:00+00:00
- Notes: |
    The persistent VM was rebuilt to pick up the new Python scanner. The VM-limited BLOCKED verdict is
    expected because the demo VM uses BIOS boot and does not expose nested virtualization flags.
    All validation commands passed fresh in this slice: make test-fast (38/38), make test-vm-boot (9/9),
    nix flake check --no-build, check_state_docs.py --bootstrap-gate, and scripts/test_hw_scan.py (14/14).

## EV-2026-07-14-001: Stateware public terminology compatibility migration

- ID: EV-2026-07-14-001
- Title: Current public workflow language uses StateSpec
- Source/System: repository diff and local validation
- Action: Updated current public documentation, generated prose, command labels,
  and tests while preserving legacy paths, IDs, fixtures, and historical records.
- Proves: The terminology migration is compatibility-safe and does not claim a
  physical package, path, schema, or repository rename.
- Type: documentation / compatibility
- as_of: 2026-07-14T00:00:00+02:00
