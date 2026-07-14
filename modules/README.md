# Modules

Reusable NixOS and home-manager modules that compose the shareable NixOS Edition.

## Layout

| Directory | Purpose | Shareable? |
| --- | --- | --- |
| `containers/` | Rootless Podman with Docker CLI compatibility | Yes |
| `desktop/` | GNOME desktop, fonts, themes, browsers, terminal | Yes |
| `devtools/` | Development CLI tools and agent runtimes | Yes |
| `gaming/` | Steam, Flatpak, VLC, GPU diagnostics | Yes (packages); GPU validation needs bare metal |
| `networking/` | Networking plumbing (currently Tailscale) | Yes |
| `remote-access/` | RDP / remote desktop helpers | Yes |
| `state-dd/` | StateSpec workflow helpers | Yes |
| `virtualization/` | libvirt, QEMU, virt-manager, nested KVM | Yes |

## Private state

No module in this directory contains secrets, API tokens, SSH keys, browser profiles, or personal credentials. Manual authentication steps are documented in the module comments and in `docs/SECRETS_AND_PERSONAL_STATE.md`.

## Composing modules

Hosts import the modules they need. For example, `hosts/ff-nixos-replica-vm/default.nix` imports the desktop, devtools, containers, remote, gaming, and virtualization modules to build the full demo system.

A future bare-metal host can import the same modules and add only hardware-specific configuration under `hosts/<name>/`.
