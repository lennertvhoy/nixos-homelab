# Secret Onboarding Framework

This repository is shareable precisely because it contains no secrets. All credentials, keys, tokens, and personal authentication state must be added after first boot, never committed.

## What never belongs in this repo

- SSH private keys (`~/.ssh/id_*`)
- GPG private keys
- API tokens and service-account keys
- `.env` files containing secrets
- Browser profiles, cookies, saved passwords
- Tailscale auth keys or tailnet state
- AI service credentials or proprietary CLI auth files
- Password manager vaults or master passwords
- Cloud CLI credentials
- Homelab endpoint names, IPs, or credentials that are not public

## Safe secret-management options

1. **sops-nix** or **agenix** — encrypt secrets in a private overlay or private repo and decrypt them at activation time.
2. **Separate private repo** — import this flake as an input and add only the private overlays.
3. **Manual one-time setup** — run the first-run wizard and vendor CLIs inside the VM or on the target host.

## First-run checklist

Run the wizard to see the steps:

```bash
lennert-first-run --dry-run
```

Then run it interactively:

```bash
lennert-first-run
```

### SSH keys

```bash
ssh-keygen -t ed25519 -C "your_email@example.com"
```

- Keep private keys in `~/.ssh/`.
- Add the public key (`~/.ssh/id_ed25519.pub`) to GitHub, GitLab, and servers.

### GitHub CLI

```bash
gh auth login
```

- Follow the browser OAuth flow.
- The token is stored in `~/.config/gh/` and never in the repo.

### Tailscale

```bash
sudo tailscale up
```

- Complete the browser OAuth flow.
- Tailscale state lives in `/var/lib/tailscale` and is not copied into the repo.

### Bitwarden / Vaultwarden

- Install the Bitwarden desktop app or browser extension from Flathub.
- Log in with your master password.
- No vault data belongs in the repo.

### Cloud CLI auth

Install and authenticate each cloud CLI you need:

- AWS: `aws configure sso` or `aws configure`
- Google Cloud: `gcloud auth login`
- Azure: `az login`
- Hetzner: `hcloud context create`

Store credentials in the vendor's default config directory, not in the repo.

### AI provider auth

Proprietary AI CLIs must be installed and authenticated per vendor instructions:

- Kimi Code
- OpenCode
- Codex CLI
- Claude Code
- Gemini CLI

No API keys or auth files belong in the repo.

## Wipe credentials guide

If you need to remove all personal credentials from a host:

```bash
rm -rf ~/.ssh/id_*
rm -rf ~/.config/gh
rm -rf ~/.config/gcloud
rm -rf ~/.aws
rm -rf ~/.azure
rm -rf ~/.config/tailscale  # optional; service state is in /var/lib/tailscale
rm -rf ~/.local/share/keyrings
```

Then rotate any exposed keys or tokens.

## Verification

Before committing, run:

```bash
git grep -i -E '(password|token|secret|api_key|private_key)' -- '*.nix' '*.md' '*.sh'
```

This should return only documentation, example placeholders like `changeme`, or references to manual setup steps.
