# Role-Based Profiles

The NixOS Edition supports a composable set of role profiles. Each profile is an explicit opt-in capability. Enable the ones that match your workflow; leave the rest disabled to keep the system lean.

## Design principles

- **Composable:** You can enable any combination of profiles. The base profile is on by default; everything else is opt-in.
- **Intentional:** A profile must have a clear purpose, included capabilities, and known caveats.
- **Honest:** GPU/gaming/AI parity is not faked. Profiles declare what is reproducible in KVM and what requires bare-metal validation or manual authentication.
- **Shareable:** No Lennert-specific paths, secrets, hostnames, or private services are hardcoded in profile modules.
- **Conservative defaults:** The default install is small; optional or proprietary tools are documented, not silently assumed.

## Available profiles

| Profile | Option | Purpose | Current state |
|---|---|---|---|
| `base` | `lennertnixos.profiles.base.enable` | Common baseline (editor default, bash completion, basic inspection tools). | On by default; small and safe. |
| `desktop` | `lennertnixos.profiles.desktop.enable` | GNOME desktop session, audio, browsers, fonts, themes, dconf defaults. | Implements `modules/desktop/gnome.nix`. |
| `developer` | `lennertnixos.profiles.developer.enable` | Dev runtimes and CLI tooling (git, gh, node, python, rust, modern shell tools, language servers). | Implements `modules/devtools/common.nix` and `modules/devtools/agents.nix`; adds `nil`, `shellcheck`, `tldr`. |
| `ai-workstation` | `lennertnixos.profiles.ai-workstation.enable` | Local AI inference (Ollama), Python ML basics, ROCm/CUDA detection helpers. | Ollama service + `lennert-ai-info`; proprietary AI CLIs require manual install/auth. |
| `trainer` | `lennertnixos.profiles.trainer.enable` | Classroom/trainer tooling (OBS, annotation, large-font terminal, demo network tools). | Adds OBS, gromit-mpx, `ghostty-big`, nmap, pandoc. |
| `homelab-admin` | `lennertnixos.profiles.homelab-admin.enable` | Network, storage, and infrastructure admin tools. | Adds `nmap`, `bind`, `mtr`, `tcpdump`, `iperf3`, `sshfs`, `rclone`, `ansible`, `opentofu`, `kubectl`, `restic`, `kopia`. |
| `gaming-media` | `lennertnixos.profiles.gaming-media.enable` | Steam, Flatpak, VLC, GPU diagnostics, native emulators. | Implements `modules/gaming/default.nix`; adds `dolphin-emu`, `retroarch`, `ppsspp`, `pcsx2`, `bottles`. GPU/Proton performance requires bare metal. |
| `vm-kvm-parity` | `lennertnixos.profiles.vm-kvm-parity.enable` | libvirt, QEMU, virt-manager, nested-KVM support. | Implements `modules/virtualization/kvm.nix`. |

## Set a profile

Edit the host configuration, e.g. `hosts/ff-nixos-replica-vm/default.nix`:

```nix
lennertnixos.profiles = {
  base.enable = true;
  desktop.enable = true;
  developer.enable = true;
  homelab-admin.enable = true;
};
```

Then rebuild:

```bash
nixos-rebuild build-vm --flake .#ff-nixos-replica-vm
```

## Which profile should I enable?

- **Minimal server or test VM:** `base` only.
- **Daily workstation:** `base`, `desktop`, `developer`.
- **AI/ML experimentation:** add `ai-workstation` to a developer workstation.
- **Teaching or streaming:** add `trainer`.
- **Homelab management:** add `homelab-admin`.
- **Gaming:** add `gaming-media` (bare metal strongly recommended for real GPU performance).
- **Nested virtualization proofs:** add `vm-kvm-parity`.

## What requires manual consent or manual steps?

- Proprietary AI CLIs (Kimi Code, Claude Code, Gemini CLI, Codex CLI, etc.) are not packaged and require vendor authentication.
- Tailscale requires `sudo tailscale up` and authentication.
- GitHub CLI (`gh`) requires `gh auth login`.
- Flatpak apps require adding the Flathub remote if you want Flathub software:
  ```bash
  flatpak remote-add --if-not-exists flathub https://flathub.org/repo/flathub.flatpakrepo
  ```
- Gaming/GPU/Proton performance is only meaningfully testable on bare metal with a real GPU.
- Ollama model downloads are on-demand and can be large.

## How do I test this safely in KVM first?

```bash
# Clone and bootstrap
./scripts/bootstrap.sh --dry-run   # review the plan
./scripts/bootstrap.sh             # install missing host tools if needed

# Build and boot the VM
make build-vm
make test-vm-boot
```

`make test-vm-boot` builds the VM, boots it, runs SSH health checks, and shuts it down cleanly. No bare-metal activation occurs.

## How do I run the bootstrap/setup script?

```bash
./scripts/bootstrap.sh --help       # show help
./scripts/bootstrap.sh --dry-run    # print the plan, make no changes
./scripts/bootstrap.sh              # check dependencies and ask before installing
```

The script detects Fedora, Ubuntu/Debian, NixOS, and macOS. It prefers Nix where available and explains manual steps when automatic installation is unsafe or unsupported.

## What is intentionally not automated?

- Bare-metal activation (`nixos-rebuild switch`, disk formatting) is guarded and refused by default. See `Makefile` guards and `docs/TRY_IT_IN_KVM.md`.
- Real external backup targets are not configured; only a local restore drill is provided.
- Browser profiles, cookies, SSH private keys, API tokens, and cloud credentials stay out of the repo.
- Per-user dotfiles that contain secrets or personal preferences are managed through `home/` but must not contain private credentials.

## Future work

- Per-profile dconf/GNOME settings where appropriate.
- More granular AI profile options (local vs remote-first, model storage policy).
- Profile-specific CI validation that exercises each profile combination.
