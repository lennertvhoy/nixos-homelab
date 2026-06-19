# WORKLOG

**Purpose:** Append-only history for completed work.

Use this file for dated session notes, verification summaries, and references to evidence artifacts.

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
- Do not install Nix on Fedora without explicit user approval.

## 2026-06-19 - Install official Nix single-user installer

**Type:** tool_install
**Status:** COMPLETE
**Git Head:** f13eb23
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
