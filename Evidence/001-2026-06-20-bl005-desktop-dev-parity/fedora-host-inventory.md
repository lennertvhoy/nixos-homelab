# Fedora Host Desktop/Dev Inventory (BL-005)

**Host:** `ff-fedora`
**Date:** 2026-06-20
**Purpose:** Capture non-secret desktop and development essentials for NixOS KVM replica parity.

## Host Summary

- **OS:** Fedora Linux 44 Workstation Edition
- **Kernel:** 7.0.12-201.fc44.x86_64
- **Desktop:** GNOME Shell 50.2 on Wayland
- **Display:** 2560x1440 @ 75 Hz, scale 1.25
- **Shell:** Bash (`/bin/bash`)

## Desktop Session

- GNOME Wayland session with GDM.
- Preferred dark color scheme.
- GTK theme: `Breeze-Dark`
- Icon theme: `Papirus-Dark`
- Cursor theme: `breeze_cursors`
- Accent color: red
- Clock shows date, seconds, and weekday.

## Terminal & Shell Workflow

- **Primary terminal:** Ghostty (bound to `<Super>Return`).
- **Shell prompt:** Starship.
- **Smart cd:** zoxide.
- **Fuzzy finder:** fzf.
- **Terminal multiplexer:** tmux (auto-attach to `default` session).
- Safe shell conveniences observed: `ll`-style aliases, `bat`/`eza` usage, `~/.local/bin` in PATH.

## Browsers

- Google Chrome 149.0.7827.155
- Mozilla Firefox 152.0

## Editor / IDE

- Visual Studio Code 1.124.2 (`code`)
- Neovim 0.12.2 (`nvim`)
- VIM 9.2 (`vim`)
- GNU nano 8.7.1 (`nano`) — current `$EDITOR`

## Git / GitHub Workflow

- git 2.54.0
- GitHub CLI (`gh`) 2.94.0
- Credential helper routes GitHub HTTPS through `gh auth git-credential`.
- Global user name/email observed (non-secret; will use placeholder in flake).

## Common CLI Development Tools

- **Containers:** podman 5.8.2
- **Node.js:** v22.22.2 / npm 10.9.7
- **Python:** 3.14.5 / pip 26.0.1
- **Rust:** rustc 1.96.0 / cargo 1.96.0 (via rustup/cargo env)
- **Build/compile:** gcc 16.1.1, g++ 16.1.1, clang 22.1.7, cmake 4.3.0
- **Debug/system:** gdb 17.1, strace 7.1, tcpdump 4.99.6
- **Modern CLI conveniences:** bat, eza, zoxide, fzf, starship, delta, lazygit, zellij
- **Nix-specific:** nixd, alejandra, nixpkgs-fmt

## Fonts

- **Sans:** Noto Sans family
- **Monospace:** JetBrains Mono (primary), Fira Code, Source Code Pro, Noto Sans Mono
- **Emoji:** Noto Color Emoji, Noto Emoji

## Deliberately Not Copied

- SSH private keys, GPG keys, and any credential stores.
- Browser profiles, cookies, or saved passwords.
- API keys, tokens, or `.env` files.
- Homebrew-specific paths and aliases.
- Agent-specific tooling paths (kimi-code, opencode, claw, openclaw).
- Host-specific sudo-askpass wrapper and custom demo aliases.
- Gaming stack (Steam, Proton, emulators, Flatpaks) — queued for BL-009.
- Tailscale / remote-access config — queued for BL-008.
- Nested virtualization enablement — queued for BL-006.

## Gaps / Honest Notes

- Some tools are installed via Homebrew or custom paths on Fedora; the NixOS replica will use native Nix packages where available.
- Ghostty is the observed terminal; if it builds cleanly in the flake it will be included, otherwise a documented fallback will be used.
- VSCode is unfree; the flake will set `allowUnfree = true` for parity. A free alternative (`vscodium`) is noted but not the primary target.
