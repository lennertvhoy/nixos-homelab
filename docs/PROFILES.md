# Role-Based Profiles

The NixOS Edition supports a small set of role profiles that control which extra packages and services are installed on a host. Profiles are modular: the base system is always present, and a profile adds a focused package set on top.

## Available profiles

| Profile | Purpose | Current state |
|---|---|---|
| `minimal` | Base system only, no extra packages. | Stub (no-op). |
| `daily-desktop` | GNOME desktop, browsers, terminal, common apps. | Default for `ff-nixos-replica-vm`; desktop packages already in `modules/desktop`. |
| `developer` | Extra dev tooling beyond `modules/devtools/common.nix`. | Adds `nil`, `shellcheck`, `tldr`. |
| `ai-agent-workstation` | Ollama/llama.cpp, Python ML, GPU tools, notebooks. | Stub; see `docs/AI_WORKSTATION_MODE.md`. |
| `trainer` | OBS, annotation tools, demo scripts, sandbox. | Stub; see `docs/TRAINER_MODE.md`. |
| `homelab-admin` | Network, storage, and infrastructure admin tools. | Adds `nmap`, `bind`, `mtr`, `tcpdump`, `iperf3`, `sshfs`, `rclone`, `ansible`, `opentofu`. |
| `gaming-media` | Steam, Flatpak, VLC, GPU diagnostics. | Gaming packages already in `modules/gaming`; profile is a stub for future grouping. |

## Set a profile

Edit the host configuration, e.g. `hosts/ff-nixos-replica-vm/default.nix`:

```nix
lennertnixos.profile = "developer";
```

Then rebuild:

```bash
nixos-rebuild build-vm --flake .#ff-nixos-replica-vm
```

## Design principles

- Profiles do not duplicate the base desktop/dev tooling already enabled by `modules/desktop`, `modules/devtools/common.nix`, and `modules/devtools/agents.nix`.
- A profile can be `minimal` to opt out of extras.
- Future slices will fill in the AI, trainer, and gaming-media profiles.
- The `homelab-admin` profile is intentionally conservative: it avoids large closed-source tools and keeps the VM image reasonable.

## Future work

- Add `ai-agent-workstation` packages (Ollama, ROCm/CUDA detection helpers, Jupyter).
- Add `trainer` packages (OBS, annotation, demo reset scripts).
- Add per-profile dconf/GNOME settings where appropriate.
- Allow combining profiles instead of choosing exactly one.
