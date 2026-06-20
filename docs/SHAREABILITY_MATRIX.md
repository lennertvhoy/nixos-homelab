# Shareability Matrix

This matrix separates what a new user can expect to work out of the box, what stays private/manual, what is still partial, and what is deliberately guarded.

## Shareable now

| Item | Evidence / pointer | Notes |
| --- | --- | --- |
| Flake structure | `flake.nix`, `flake.lock` | Pins `nixos-26.05`, `home-manager`, `disko` |
| KVM demo host | `hosts/ff-nixos-replica-vm/` | Builds and boots with `nixos-rebuild build-vm --flake .#ff-nixos-replica-vm` |
| Desktop baseline | `modules/desktop/gnome.nix`, `Evidence/001-2026-06-20-bl005-desktop-dev-parity/` | GNOME, dark theme, fonts, browsers, terminal |
| Dev tools | `modules/devtools/common.nix`, `modules/devtools/agents.nix` | git, gh, Node, Python, Rust, modern shell tools |
| Shell workflow | `home/ff/home.nix` | bash, starship, zoxide, fzf, bat, eza, tmux, zellij |
| Rootless containers | `modules/containers/podman.nix`, `Evidence/003-2026-06-20-kvm-functional-parity-sprint/containers-proof.md` | Podman + Docker CLI alias, bind mounts, ports, compose |
| VM launch scripts | `scripts/run-vm-*.sh`, `Evidence/003-2026-06-20-kvm-functional-parity-sprint/launch-scripts-proof.md` | desktop, nested, SSH-only, headless modes |
| Nested virtualization | `modules/virtualization/kvm.nix`, `Evidence/002-2026-06-20-bl006-nested-virtualization-parity/` | libvirt, QEMU, virt-manager, nested KVM proven |
| Documentation | `README.md`, `docs/PRODUCT_VISION.md`, `docs/TRY_IT_IN_KVM.md`, `docs/SECRETS_AND_PERSONAL_STATE.md` | Public, shareable guidance |

## Manual / private

These require Lennert-specific credentials or decisions and are not part of the shareable flake.

| Item | Manual step | Why it stays private |
| --- | --- | --- |
| Tailscale login | `sudo tailscale up` in a browser | Auth key is personal |
| GitHub auth | `gh auth login` | Personal access / SSO |
| SSH keys | generate `~/.ssh/id_*` and distribute public key | Private key must never be committed |
| Browser profiles | sign in to Chrome/Firefox sync | Cookies, passwords, history |
| Cloud credentials | install `gcloud`, `awscli`, etc., and authenticate | Service-account keys are secrets |
| AI service auth | install proprietary AI CLIs and log in | Tokens are personal |
| Homelab endpoints | configure known hosts, DNS, Tailscale machine names | Network topology is private |
| Personal files | copy from backup or sync | Not shareable by definition |

## Partial / later

These are present in the config but not fully validated or complete.

| Item | Current state | Next step |
| --- | --- | --- |
| Gaming/GPU proof | Steam, Flatpak, VLC installed; GPU tools present | Validate on bare metal; configure Flathub |
| Steam runtime | package on PATH; no GPU passthrough in KVM | Test in graphical session after Flathub config |
| Flathub setup | Flatpak installed but no remote configured | Add `flathub` remote declaratively or document manual step |
| Proprietary AI CLIs | open-source runtimes present; CLIs not installed | Install and auth manually per vendor |
| Sunshine / Moonlight | not configured | Add only if needed for game streaming |
| Backup / restore | not defined | Choose backup target and write restore procedure |
| User acceptance | not obtained | Lennert tests the VM and approves |

## Guarded

These are blocked by policy and require explicit human approval before proceeding.

| Item | Guard | Why |
| --- | --- | --- |
| Bare-metal host `ff-baremetal` | placeholder only | Physical activation can reformat disks |
| `nixos-anywhere` | not wired | Reserved for later, supervised deployment |
| Disk formatting | not declaratively applied | Risk of data loss |
| Destructive install paths | forbidden | No automatic bare-metal switch |

## How to read this matrix

- **Shareable now** items should work for anyone who clones the repo and follows `docs/TRY_IT_IN_KVM.md`.
- **Manual / private** items are intentionally left to the operator.
- **Partial / later** items are honest gaps; they do not block cloning or building the VM.
- **Guarded** items are safety gates, not product goals.
