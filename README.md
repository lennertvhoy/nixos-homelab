# Lennert's NixOS Edition

A shareable, flake-first NixOS configuration for a reproducible dev/AI/homelab workstation.

This repository is the foundation of a NixOS-based Linux system: version-controlled, declarative, and validated inside a KVM virtual machine before it ever touches real hardware. It is designed so other technical users can clone it, build the VM, and see the system in action without needing Lennert's private credentials, hardware, or manual setup.

> **Status:** shareable foundation, not a finished distribution. See [docs/PRODUCT_VISION.md](docs/PRODUCT_VISION.md) for the product direction and [docs/SHAREABILITY_MATRIX.md](docs/SHAREABILITY_MATRIX.md) for what is public, private, partial, or guarded.

---

## 1. What is this?

A NixOS flake that defines a complete desktop system:

- GNOME desktop with dark theme and modern fonts
- Development shell workflow (bash, starship, zoxide, fzf, bat, eza, tmux, zellij, lazygit, git, gh)
- Editors and IDEs (VSCode, neovim, vim, nano)
- Browsers (Google Chrome, Firefox)
- Rootless containers with Podman and Docker CLI compatibility
- Tailscale daemon for private mesh networking
- Gaming/media baseline (Steam, Flatpak, VLC, Mesa/Vulkan diagnostics)
- Nested KVM virtualization stack (libvirt, QEMU, virt-manager)
- Reproducible VM launch scripts

The configuration is built and tested as a KVM guest named `ff-nixos-replica-vm`. The same modules can later be composed into a bare-metal host, but that path is intentionally guarded.

## 2. Who is it for?

- **Lennert** as the primary author and user.
- **Other technical users** who want a reproducible NixOS workstation reference they can inspect, build, and run in a VM.
- **AI coding agents** that need a declarative, machine-checkable system to extend safely.

It is not a turn-key Linux distribution for beginners, and it is not a generic NixOS installer.

## 3. Why NixOS / flakes?

- **Reproducible:** `nixos-rebuild build-vm --flake .#ff-nixos-replica-vm` produces the same system generation from the same Git commit.
- **Declarative:** packages, services, users, and settings live in Git, not in imperative install notes.
- **Rollback:** every `nixos-rebuild` keeps the previous generation as a boot entry.
- **Shareable:** the flake input pins are locked in `flake.lock`, so others can evaluate the same configuration without guessing channels.

## 4. What can someone try today?

Build and run the KVM demo in a few commands:

```bash
make build-vm   # or: nixos-rebuild build-vm --flake .#ff-nixos-replica-vm
make run-vm     # or: ./scripts/run-vm-desktop.sh
```

Then log in as user `ff` with the initial password `changeme` and open a terminal.

For nested-virtualization passthrough:

```bash
make run-vm-nested   # or: ./scripts/run-vm-nested.sh
```

For SSH-only access:

```bash
make run-vm-ssh      # or: ./scripts/run-vm-ssh.sh
ssh -p 2222 ff@localhost
```

## 5. How to build the VM

Requires the Nix package manager with flakes enabled:

```bash
nix --version                     # needs 2.34+ with flakes
nixos-rebuild build-vm --flake .#ff-nixos-replica-vm
```

If `nixos-rebuild` is not on PATH, use:

```bash
nix run nixpkgs#nixos-rebuild -- build-vm --flake .#ff-nixos-replica-vm
```

The build produces a `./result` symlink that contains the VM runner.

## 6. How to run the VM

```bash
./scripts/run-vm-desktop.sh
```

This starts the VM with VNC on `:1` (localhost:5901) and SSH forwarded to `localhost:2222`.

Other launch modes:

| Script | Use case |
| --- | --- |
| `scripts/run-vm-desktop.sh` | Graphical desktop via VNC |
| `scripts/run-vm-nested.sh` | Nested-virt passthrough (`-cpu host`) |
| `scripts/run-vm-ssh.sh` | Headless with SSH only |
| `scripts/run-vm-headless.sh` | Headless with VNC and monitor socket |

## 7. How to run nested-virt mode

```bash
make run-vm-nested
# or
./scripts/run-vm-nested.sh
```

This exports `QEMU_OPTS="-cpu host"` so the guest can see the host's virtualization extensions. Inside the VM you can then run:

```bash
ls -la /dev/kvm
virsh --version
qemu-system-x86_64 --version
```

See [Evidence/002-2026-06-20-bl006-nested-virtualization-parity/](Evidence/002-2026-06-20-bl006-nested-virtualization-parity/) for the original nested-virt proof.

## 8. Command suite and local docs portal

After booting the VM (or on a NixOS host with the `lennert-cli` module enabled), these commands are available:

```bash
lennert-system-about      # system summary
lennert-doctor            # health check report
lennert-hw-scan           # hardware compatibility scan
lennert-first-run         # first-run setup wizard
```

Run with `--help` for usage and `--json` for machine-readable output where supported.

Serve the documentation locally:

```bash
make docs-portal
```

Then open <http://127.0.0.1:8088>.

## 9. What is included

- **modules/desktop/** — GNOME, fonts, themes, browsers, terminal
- **modules/devtools/** — common dev CLI tools and agent runtimes
- **modules/containers/** — rootless Podman with Docker compatibility
- **modules/remote/** — Tailscale daemon and firewall rules
- **modules/gaming/** — Steam, Flatpak, VLC, GPU diagnostics
- **modules/virtualization/** — libvirt, QEMU, virt-manager, nested KVM support
- **modules/state-dd/** — StateDD workflow helpers
- **home/ff/** — home-manager configuration for user `ff`
- **hosts/ff-nixos-replica-vm/** — KVM demo host
- **hosts/ff-baremetal/** — guarded future bare-metal host (placeholder)
- **scripts/** — reproducible VM launch scripts

## 10. What is deliberately excluded

Nothing private is copied into the shareable flake:

- SSH private keys
- Browser profiles, cookies, saved passwords, extensions
- API tokens, cloud credentials, `.env` files
- Tailscale auth keys or tailnet state
- AI service credentials
- Proprietary AI CLI installers (Kimi Code, OpenCode, Codex, Claude, Gemini)
- Personal files, wallpapers, or homelab endpoint details
- Any automatic bare-metal activation or disk formatting

See [docs/SECRETS_AND_PERSONAL_STATE.md](docs/SECRETS_AND_PERSONAL_STATE.md) for the boundary between shareable configuration and private setup.

## 11. What requires manual authentication

| Service | State in flake | Manual step required |
| --- | --- | --- |
| Tailscale | daemon enabled, firewall trusted | `sudo tailscale up` in a browser |
| GitHub CLI | package installed | `gh auth login` |
| Git credentials | git config present | user provides credentials or SSH key |
| Browser sync | package installed | sign in to Chrome/Firefox sync |
| Cloud SDKs | not installed by default | install and authenticate manually |
| Proprietary AI CLIs | not installed by default | install and authenticate manually |
| Steam | package installed | sign in to Steam manually |

## 12. Maintenance workflow

Keep the system up to date safely:

```bash
make update-lock       # optional: update flake.lock, review the diff
make update-check      # StateDD hygiene + nix flake check
make update-build-vm   # build the KVM demo VM
make update-test-vm    # boot the VM and run inside-VM checks
make update-promote    # print the promotion checklist (does not push)
```

Rollback paths are documented in [docs/BACKUP_AND_ROLLBACK.md](docs/BACKUP_AND_ROLLBACK.md) and [docs/UPDATE_AND_MAINTENANCE.md](docs/UPDATE_AND_MAINTENANCE.md).

## 13. What is not yet finished

- Gaming/GPU validation is partial: packages are present but real Proton/controller performance needs bare-metal testing.
- Flathub remote is not pre-configured.
- Real backup target is not configured; local restore drill is proven via `lennert-backup-demo`.
- Bare-metal host `ff-baremetal` remains a placeholder.
- Proprietary AI agent tooling requires manual install/auth.
- Role profiles are a foundation: only `developer` and `homelab-admin` package groupings are implemented.
- Local AI workstation, trainer/classroom, and full accessibility options are documented but not fully implemented.
- Automated CI/build checks are not yet wired.

See [BACKLOG.md](BACKLOG.md) and [NEXT_ACTIONS.md](NEXT_ACTIONS.md) for active work.

## 13. Why bare-metal activation is guarded

The `ff-baremetal` host exists only as a placeholder. Activating this configuration on a physical machine means disk partitioning, bootloader installation, and potential data loss. That path is blocked until:

1. The KVM demo is accepted as a faithful preview.
2. A backup target and rollback plan exist.
3. NixOS installation media is ready.
4. Lennert explicitly approves the activation.

Do not run `nixos-rebuild switch` against bare metal or use `nixos-anywhere` without explicit human approval.

---

## Repository contract

This repo uses the State Driven Development workflow. Agents should read these files in order:

1. [AGENTS.md](AGENTS.md) — operating contract
2. [STATUS.md](STATUS.md) — short current truth
3. [PROJECT_STATE.yaml](PROJECT_STATE.yaml) — structured current truth
4. [NEXT_ACTIONS.md](NEXT_ACTIONS.md) — active queue
5. [BACKLOG.md](BACKLOG.md) — strategic roadmap
6. [WORKLOG.md](WORKLOG.md) — append-only history

## License

See [LICENSE](LICENSE) and [LICENSE_FAQ.md](LICENSE_FAQ.md).
