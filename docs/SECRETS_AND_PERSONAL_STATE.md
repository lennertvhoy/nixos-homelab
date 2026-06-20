# Secrets and Personal State Boundary

This document defines what is deliberately kept out of the shareable flake and why. The goal is to make the repository cloneable, buildable, and runnable by other people without exposing Lennert's private identity, credentials, or manual setup.

## What never belongs in this repo

The following items must never be committed to the repository:

- SSH private keys (`~/.ssh/id_*`)
- GPG private keys
- API tokens, service-account keys, or cloud credentials
- `.env` files containing secrets
- Browser profiles, cookies, saved passwords, or extension data
- Tailscale auth keys or tailnet state
- AI service credentials or proprietary CLI auth files
- Password manager vaults or master passwords
- Personal documents, photos, or downloads
- Homelab endpoint names, IPs, or credentials that are not public

## What the flake configures without secrets

| Area | Shareable config | Private state that stays manual |
| --- | --- | --- |
| User account | user `ff` with initial password `changeme` | Real password must be changed manually after first login |
| SSH server | OpenSSH enabled on port 22 | SSH host keys are generated on first boot; authorized_keys must be added manually |
| Tailscale | daemon enabled, `tailscale0` trusted | `sudo tailscale up` and browser OAuth |
| Git | git and gh installed, basic config present | `gh auth login`, SSH signing key, personal `.gitconfig` overrides |
| Browsers | Chrome and Firefox installed | Sync, profiles, extensions, passwords added manually |
| Containers | rootless Podman, Docker alias | Registry credentials, image pull secrets |
| Cloud SDKs | not installed by default | install and authenticate outside the flake |
| AI CLIs | not installed by default | install and authenticate per vendor instructions |

## How to add private state safely

For a personal bare-metal deployment, use one of these approaches instead of committing secrets:

1. **sops-nix** or **agenix** for encrypted secrets that are decrypted at activation time.
2. **A separate private repo** that imports this flake as an input and adds only the private overlays.
3. **Manual one-time setup** inside the VM or on the target host after first boot.

The shareable modules must remain usable without any of these private additions.

## Verification

Before claiming the boundary is clean:

```bash
git grep -i -E '(password|token|secret|api_key|private_key)' -- '*.nix' '*.md' '*.sh'
```

This search should return only documentation, example placeholders like `changeme`, or references to manual setup steps.
