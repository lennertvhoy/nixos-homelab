# BACKLOG - Strategic Roadmap

**Product:** Lennert's NixOS Edition
**Execution Mode:** bootstrap
**Updated At:** 2026-06-20

## Purpose

This backlog tracks the evolution of a shareable, flake-first NixOS configuration. The project is no longer framed as a Fedora migration candidate; it is a NixOS Edition foundation validated in KVM, with bare-metal activation guarded until explicit human approval.

## NOW

- [BL-016] **Backup / rollback / restore drill** — restic module, `lennert-backup-status`, `lennert-backup-demo` local restore drill, updated `docs/BACKUP_AND_ROLLBACK.md`. Real external target remains manual follow-up.
- [BL-017] **Update and maintenance workflow** — Makefile `update-lock/check/build-vm/test-vm/promote`, `docs/UPDATE_AND_MAINTENANCE.md`, README maintenance section.
- [BL-018] **Automated VM test suite** — `scripts/test-vm-boot.sh`, `make test-vm-boot`, `make test-all`; VM boots, SSH checks run, VM shuts down cleanly.

## NEXT

The remaining value features identified for the shareable NixOS Edition.

- [BL-019] **Role-based profiles** — minimal, daily-desktop, developer, ai-agent-workstation, trainer/classroom, homelab-admin, gaming-media. *(foundation: modules/profiles + docs/PROFILES.md; developer and homelab-admin package groupings)*
- [BL-020] **First-run setup wizard** — Git name/email, GitHub CLI auth, Tailscale auth, Flathub setup, SSH key generation, browser profile notes, AI CLI auth notes, timezone/keyboard/language checks. *(foundation: lennert-first-run script with --dry-run)*
- [BL-021] **Doctor / health-check command** — flake health, NixOS generation, internet, disk space, Podman, Tailscale, GitHub auth, Flatpak/Flathub, Steam/GPU/Vulkan, SSH, backup status, bare-metal guard status. *(foundation: lennert-doctor script)*
- [BL-022] **Try-it / release path** — clone/build/run guide, GitHub release plan, future QCOW2 or ISO plan, screenshots/demo assets, troubleshooting. *(foundation: docs updated; release artifacts not yet built)*
- [BL-023] **Hardware compatibility scanner** — CPU virtualization, GPU, Wi-Fi, Bluetooth, audio, webcam, disks, secure boot, battery/laptop state, monitors/refresh rate, input devices. *(foundation: lennert-hw-scan script)*
- [BL-024] **Install safety guardrails** — make build-vm allowed, make run-vm allowed, make switch blocked by default, bare-metal install requires explicit approval file, disk formatting forbidden unless approved, dangerous commands documented and guarded. *(foundation: Makefile guardrails + approval-file policy)*
- [BL-025] **Local documentation portal** — local static docs server or generated site covering getting started, installed features, update instructions, containers, Tailscale, AI tools, recovery, known limitations, secrets boundary. *(foundation: scripts/serve-docs.py + make docs-portal)*
- [BL-026] **Secret onboarding framework** — SSH key setup, gh auth, Tailscale auth, Bitwarden/Vaultwarden notes, sops-nix or agenix placeholder, cloud CLI auth checklist, AI provider auth checklist, wipe credentials guide. *(foundation: docs/SECRET_ONBOARDING.md)*
- [BL-027] **Classroom / trainer mode** — presentation tools, OBS/screen recording, annotation tools, packet/networking tools, terminal zoom/readability, demo reset scripts, student-safe sandbox, local Markdown notes, example labs. *(foundation: docs/TRAINER_MODE.md)*
- [BL-028] **Homelab admin mode** — nmap, dig/bind tools, mtr, tcpdump, iperf3, sshfs, rclone, restic/kopia/borg candidate, ansible, opentofu/terraform, kubectl/helm optional, Tailscale-first admin docs. *(foundation: docs/HOMELAB_ADMIN_MODE.md + homelab-admin profile packages)*
- [BL-029] **Local AI workstation mode** — Ollama or llama.cpp path, Python ML/dev basics, ROCm/CUDA detection docs, Jupyter or VSCode notebooks, OpenAI/Anthropic/Gemini/Kimi manual-auth docs, agent CLI install notes, local model storage policy, GPU capability checker. *(foundation: docs/AI_WORKSTATION_MODE.md)*
- [BL-030] **Data sync and personal files strategy** — Syncthing, rclone, Nextcloud, Google Drive notes, backup folder conventions, Documents/Projects layout, Downloads cleanup, dotfiles separation, large media exclusion. *(foundation: docs/DATA_SYNC_AND_FILES.md)*
- [BL-031] **Accessibility / readability defaults** — larger terminal font option, high contrast option, reduced animations, read-aloud/TTS tools, screen magnifier, keyboard-only usability, Belgian keyboard defaults, Dutch/English language choices. *(foundation: docs/ACCESSIBILITY.md)*
- [BL-032] **system-about / explain-my-system command** — system name/version, NixOS version, enabled profile, installed modules, update instructions, docs portal link, doctor command, manual/private status, support/debug info. *(foundation: lennert-system-about script)*
- [BL-019] **Role-based profiles** — minimal, daily-desktop, developer, ai-agent-workstation, trainer/classroom, homelab-admin, gaming-media. *(foundation this slice: modules/profiles + docs/PROFILES.md; developer and homelab-admin package groupings)*
- [BL-020] **First-run setup wizard** — Git name/email, GitHub CLI auth, Tailscale auth, Flathub setup, SSH key generation, browser profile notes, AI CLI auth notes, timezone/keyboard/language checks. *(foundation this slice: lennert-first-run script with --dry-run)*
- [BL-021] **Doctor / health-check command** — flake health, NixOS generation, internet, disk space, Podman, Tailscale, GitHub auth, Flatpak/Flathub, Steam/GPU/Vulkan, SSH, backup status, bare-metal guard status. *(foundation this slice: lennert-doctor script)*
- [BL-022] **Try-it / release path** — clone/build/run guide, GitHub release plan, future QCOW2 or ISO plan, screenshots/demo assets, troubleshooting. *(foundation this slice: docs updated; release artifacts not yet built)*
- [BL-023] **Hardware compatibility scanner** — CPU virtualization, GPU, Wi-Fi, Bluetooth, audio, webcam, disks, secure boot, battery/laptop state, monitors/refresh rate, input devices. *(foundation this slice: lennert-hw-scan script)*
- [BL-024] **Install safety guardrails** — make build-vm allowed, make run-vm allowed, make switch blocked by default, bare-metal install requires explicit approval file, disk formatting forbidden unless approved, dangerous commands documented and guarded. *(foundation this slice: Makefile guardrails + approval-file policy)*
- [BL-025] **Local documentation portal** — local static docs server or generated site covering getting started, installed features, update instructions, containers, Tailscale, AI tools, recovery, known limitations, secrets boundary. *(foundation this slice: scripts/serve-docs.py + make docs-portal)*
- [BL-026] **Secret onboarding framework** — SSH key setup, gh auth, Tailscale auth, Bitwarden/Vaultwarden notes, sops-nix or agenix placeholder, cloud CLI auth checklist, AI provider auth checklist, wipe credentials guide. *(foundation this slice: docs/SECRET_ONBOARDING.md)*
- [BL-027] **Classroom / trainer mode** — presentation tools, OBS/screen recording, annotation tools, packet/networking tools, terminal zoom/readability, demo reset scripts, student-safe sandbox, local Markdown notes, example labs. *(foundation this slice: docs/TRAINER_MODE.md)*
- [BL-028] **Homelab admin mode** — nmap, dig/bind tools, mtr, tcpdump, iperf3, sshfs, rclone, restic/kopia/borg candidate, ansible, opentofu/terraform, kubectl/helm optional, Tailscale-first admin docs. *(foundation this slice: docs/HOMELAB_ADMIN_MODE.md + homelab-admin profile packages)*
- [BL-029] **Local AI workstation mode** — Ollama or llama.cpp path, Python ML/dev basics, ROCm/CUDA detection docs, Jupyter or VSCode notebooks, OpenAI/Anthropic/Gemini/Kimi manual-auth docs, agent CLI install notes, local model storage policy, GPU capability checker. *(foundation this slice: docs/AI_WORKSTATION_MODE.md)*
- [BL-030] **Data sync and personal files strategy** — Syncthing, rclone, Nextcloud, Google Drive notes, backup folder conventions, Documents/Projects layout, Downloads cleanup, dotfiles separation, large media exclusion. *(foundation this slice: docs/DATA_SYNC_AND_FILES.md)*
- [BL-031] **Accessibility / readability defaults** — larger terminal font option, high contrast option, reduced animations, read-aloud/TTS tools, screen magnifier, keyboard-only usability, Belgian keyboard defaults, Dutch/English language choices. *(foundation this slice: docs/ACCESSIBILITY.md)*
- [BL-032] **system-about / explain-my-system command** — system name/version, NixOS version, enabled profile, installed modules, update instructions, docs portal link, doctor command, manual/private status, support/debug info. *(foundation this slice: lennert-system-about script)*

## DONE

- [BL-015] **Shareable NixOS Edition Value Foundation** — command suite, Makefile guardrails, local docs portal, role profile foundation, VM test suite foundation, supporting value docs.
- [BL-016] **Backup / rollback / restore drill** — restic module, backup status command, local restore drill command, updated backup/rollback docs. Real external target not yet configured.
- [BL-017] **Update and maintenance workflow** — Makefile update targets and promotion checklist, `docs/UPDATE_AND_MAINTENANCE.md`, README maintenance section.
- [BL-018] **Automated VM test suite** — `scripts/test-vm-boot.sh`, `make test-vm-boot`, `make test-all`; bounded VM boot with SSH checks and clean shutdown.
- [BL-001] Capture the current Fedora baseline (packages, Flatpaks, dconf, dotfiles, services).
- [BL-002] Architecture lock + KVM parity spec (flake-first, nixos-anywhere later, bare metal blocked).
- [BL-003] Create the flake skeleton using NixOS 26.05 (`flake.nix`, `hosts/`, `modules/`, `home/`, `secrets/`).
- [BL-004] Build the base bootable NixOS KVM VM (`ff-nixos-replica-vm`) with GNOME, user `ff`, and dev tools.
- [BL-005] Desktop/dev parity: GNOME settings, browser defaults, shell config, and essential GUI apps.
- [BL-006] Virtualization/nested virtualization parity: libvirt, qemu, nested KVM proven inside the replica.
- [BL-007] Containers/Podman/Docker parity: rootless Podman, Docker compatibility, bind mounts, ports, compose proven.
- [BL-008] Tailscale/remote-access: daemon configured; requires manual auth.
- [BL-009] Gaming/Steam/Flatpak/media: package baseline present; requires Flathub config and GPU validation.
- [BL-010] Agent/dev workflow: open-source runtimes present; proprietary AI CLIs need manual install/auth.
- [BL-011] VM launch ergonomics and reproducibility: tracked launch scripts for desktop, nested-virt, SSH, and headless modes.
- [BL-012] Parity gap matrix and migration dashboard: `docs/PARITY_MATRIX.md` published.
- [BL-013] Shareable NixOS Edition reframe: correct product framing across docs and state files while preserving BL-007 to BL-012 work.

## WATCHLIST

- Imperative drift on the Fedora host while the flake is being built.
- Gaming/GPU passthrough feasibility inside a VM and on bare metal.
- Unverified hardware assumptions about ff-fedora.
- Nested-virt CPU passthrough (`-cpu host`) is reproducible via `scripts/run-vm-nested.sh`.
- Bare-metal activation remains guarded until explicit human approval.
- Scope creep: the 17 value features must stay modular and not bloat the base VM.
