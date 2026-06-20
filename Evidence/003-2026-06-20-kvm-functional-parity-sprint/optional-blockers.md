# Remaining Blockers and Partial Gaps

**Date:** 2026-06-20
**Sprint:** BL-007 through BL-012

## Partial workstreams

### BL-009 — Gaming / media baseline

- **What works:** `steam`, `flatpak`, `vlc`, `mesa-demos`, `vulkan-tools`, and
  `libva-utils` are installed and on PATH.
- **What is missing:** Flathub remote is not configured; GPU/Proton performance,
  controller passthrough, and Sunshine/Moonlight behavior cannot be validated
  inside a generic KVM VM.
- **Why it is partial, not blocked:** The package baseline is present; the
  remaining work is configuration and bare-metal performance validation.

### BL-010 — Agent / dev workflow parity

- **What works:** Node.js, npm, Python 3, git, GitHub CLI, and Rust are
  installed declaratively.
- **What is missing:** Proprietary AI CLIs (Kimi Code, OpenCode, OpenClaw,
  Codex CLI, Claude Code, Gemini CLI) require manual installation and
  authentication.
- **Why it is partial, not blocked:** The open-source runtime foundation is
  proven; vendor-specific auth cannot be automated without secrets.

## Manual-auth-needed items

- **Tailscale (BL-008):** daemon is running; user must run `sudo tailscale up`
  and authenticate.
- **Browser profiles / secrets:** must be recreated or exported/imported
  through an approved secret process.
- **Google/Cloud credentials:** must be re-authenticated via vendor tools.
- **Homelab access:** new SSH keys and Tailscale auth are required.

## Blocked items

- **Backups / rollback:** no backup target, restore procedure, or NixOS
  installation media yet.
- **User acceptance:** the user has not yet tested the replica and approved
  migration.

## Hard rule

Bare-metal migration remains **blocked** until the user explicitly approves
functional parity and the blocked items above are resolved.
