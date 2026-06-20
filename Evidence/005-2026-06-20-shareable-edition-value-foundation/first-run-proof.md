# First-Run Wizard Proof

**Date:** 2026-06-20
**Slice:** BL-015 Shareable NixOS Edition Value Foundation

## What it does

`lennert-first-run` is a guided, non-destructive first-run wizard. It supports `--dry-run` so users can preview every step without making changes. It never stores secrets in the repository.

## Proof inside the VM

```bash
$ lennert-first-run --dry-run
Lennert's NixOS Edition — First-Run Wizard
==========================================
Mode: DRY-RUN (no changes)

This wizard helps you complete the setup that cannot be done declaratively:
authentication, SSH keys, browser profiles, and personal preferences.
No secrets are stored in the repository.

--- Timezone, keyboard, and language ---
Current timezone: Europe/Brussels
Check with: timedatectl
Current keyboard layout: unknown
Check with: localectl
Current locale: en_US.UTF-8
Verify these match your location (default is Europe/Brussels + Belgian keyboard).

--- Git identity ---
Current user.name:  ff
Current user.email: ff@localhost

Step: Set Git user.name
[dry-run] would prompt to run: git config --global user.name 'Your Name'

Step: Set Git user.email
[dry-run] would prompt to run: git config --global user.email 'you@example.com'

--- GitHub CLI authentication ---

Step: Authenticate with GitHub
[dry-run] would prompt to run: gh auth login

--- Tailscale authentication ---

Step: Join your Tailscale tailnet
[dry-run] would prompt to run: sudo tailscale up

--- Flathub setup ---

Step: Add the Flathub remote
[dry-run] would prompt to run: flatpak remote-add --user --if-not-exists flathub https://flathub.org/repo/flathub.flatpakrepo
```

## Safety properties verified

- `--dry-run` prints commands without executing them.
- No secrets are collected or stored.
- GitHub CLI, Tailscale, and Flathub steps are presented as manual actions.
- Browser profiles and AI CLI auth are documented as out-of-repo.

## Files

- `scripts/bin/lennert-first-run`
- `docs/SECRET_ONBOARDING.md`
