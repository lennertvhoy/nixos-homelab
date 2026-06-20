# Functional Feature Dashboard

**Purpose:** Track which parts of the NixOS Edition are proven in the KVM demo host, which need manual auth, and which remain guarded or incomplete. This dashboard originally grew out of the BL-012 migration parity sprint; it is now maintained as a live feature matrix for the shareable NixOS Edition foundation.

**⚠️ Bare-metal activation is guarded.** Activating this configuration on a physical host is blocked until Lennert explicitly approves it. This matrix documents KVM readiness, not a migration go-ahead.

## Matrix

| Workstream | Status | Proof / evidence pointer | Remaining gap | Shareability impact | Next action |
|---|---|---|---|---|---|
| Desktop/dev baseline | proven | `Evidence/001-2026-06-20-bl005-desktop-dev-parity/` — GDM login, GNOME desktop, Ghostty terminal, `nixos-version` | Low. Fine-tuning dconf/theme parity can happen later. | A new user can log in and work productively. | Keep GNOME defaults stable; accept user tweaks. |
| Nested virtualization | proven | `Evidence/002-2026-06-20-bl006-nested-virtualization-parity/` — `/dev/kvm` inside replica, nested Alpine VM boots under `-enable-kvm` | Replica must be launched with `-cpu host`; default `build-vm` runner uses `-cpu max`. | VM workloads can run inside the NixOS host when launched with the nested runner. | Make nested-virt CPU passthrough reproducible without manual `QEMU_OPTS`. |
| Containers (Podman/Docker compat) | proven | `Evidence/003-2026-06-20-kvm-functional-parity-sprint/containers-proof.md` — rootless Podman, Docker alias, bind mount, published port, compose | Low. Registry mirrors and host secrets require manual setup. | Dev and homelab container workflows are unblocked. | Document common compose patterns. |
| Tailscale/remote access | manual-auth-needed | `Evidence/003-2026-06-20-kvm-functional-parity-sprint/remote-proof.md` — daemon running, status `Logged out.` | Node must be enrolled with `sudo tailscale up` by a human. | Remote access works after the operator authenticates. | Operator runs `sudo tailscale up` and verifies mesh/SSH reachability. |
| Gaming/media baseline | partial | `Evidence/003-2026-06-20-kvm-functional-parity-sprint/gaming-media-proof.md` — Steam/Flatpak/VLC installed; GPU tools present but not meaningfully testable | Flathub remote not configured; GPU/Proton performance cannot be validated inside KVM. | Package baseline is present; real performance needs bare-metal validation. | Add Flathub remote; launch Steam in a graphical session; document GPU limitations. |
| AI agent tooling | partial | `Evidence/003-2026-06-20-kvm-functional-parity-sprint/agent-tooling-proof.md` — Node, Python, git, gh, Rust installed; proprietary CLIs tracked | Proprietary AI CLIs require manual install/auth. | Open-source dev runtimes work; AI agent workflows depend on vendor auth. | Install and authenticate required AI CLIs manually; verify they work inside the replica. |
| Browser profiles / secrets | manual-auth-needed | No evidence artifact | Browser profiles, saved passwords, extensions, and cookies cannot be migrated declaratively. | High touch for the user; no secrets belong in the flake. | Use password manager / sync; do not copy secrets into the repo. |
| Google/Cloud credentials | manual-auth-needed | No evidence artifact | Cloud SDK auth requires manual re-authentication. | CI/CD and cloud storage workflows depend on credentials outside the flake. | Re-authenticate via vendor CLI; store credentials outside the repo. |
| Homelab access | manual-auth-needed | No evidence artifact | SSH keys, Tailscale auth, and homelab service credentials must be provisioned manually. | Without this, the host cannot reach other homelab devices. | Provision SSH keys and Tailscale auth manually; verify reachability. |
| Performance / GPU | out-of-scope-for-KVM | Host baseline in `PROJECT_STATE.yaml` (Mesa, Vulkan, Steam devices) | GPU passthrough and native GPU performance cannot be validated inside a KVM VM without PCI passthrough. | Gaming/ML workloads may behave differently on bare metal. | Validate on target bare-metal host after guarded activation. |
| Backups / rollback | blocked | No evidence artifact | No backup target, rollback procedure, or recovery media configured yet. | Unsafe to activate on bare metal without a rollback plan. | Define backup target and restore procedure; create NixOS installation media. |
| User acceptance | blocked | No evidence artifact | Lennert has not yet approved the KVM replica as the new baseline. | Bare-metal activation cannot proceed without explicit sign-off. | Lennert tests replica for daily workflows and approves or files next backlog items. |

## How to use this dashboard

1. Update the **Status** column after each verified slice.
2. Link each proven claim to an artifact under `Evidence/<number>-<date>-<slug>/` and add an entry to `docs/EVIDENCE_LOG.md`.
3. Do not change a row to `proven` or `done` without direct verification inside the KVM replica.
4. Only Lennert can move **User acceptance** out of `blocked`.
5. When every row is either `proven`, `done`, `manual-auth-needed`, or `out-of-scope-for-KVM`, the dashboard supports a bare-metal activation proposal — but activation remains guarded until explicit approval.
