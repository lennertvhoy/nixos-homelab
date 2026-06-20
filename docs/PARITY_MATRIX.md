# Parity Gap Matrix / Migration Dashboard

**Purpose:** Go / no-go dashboard for migrating `ff-fedora` (Fedora Linux 44 Workstation) to the declarative NixOS configuration built in this repository. Each row states the current parity status, the evidence that supports it, the remaining gap, and the next action required before bare-metal migration can be considered.

**⚠️ Migration Blocker:** Bare-metal migration is **blocked** until the user explicitly approves functional parity after testing the KVM replica. Browser profiles, SSH keys, API keys, and Tailscale auth must be recreated manually or through an approved secret process.

## Matrix

| Workstream | Status | Proof / Evidence pointer | Remaining gap | Migration impact | Next action |
|---|---|---|---|---|---|
| Desktop/dev parity | proven | `Evidence/001-2026-06-20-bl005-desktop-dev-parity/` — GDM login, GNOME desktop, Ghostty terminal, `nixos-version` | Low. GNOME defaults, browser defaults, and shell conveniences are present; fine-tuning dconf/theme parity can happen post-migration. | User can log in and work productively. | Capture user sign-off during BL-011 acceptance. |
| Nested virtualization | proven | `Evidence/002-2026-06-20-bl006-nested-virtualization-parity/` — `/dev/kvm` inside replica, nested Alpine VM boots under `-enable-kvm` | Replica must be launched with `-cpu host`; default `build-vm` runner uses `-cpu max`, which hides nested virt extensions. | Existing VM workloads can continue running inside the NixOS host. | Make nested-virt CPU passthrough reproducible without manual `QEMU_OPTS`. |
| Containers (Podman/Docker compat) | proven | `Evidence/003-2026-06-20-kvm-functional-parity-sprint/containers-proof.md` — rootless Podman, Docker alias, bind mount, published port, compose | Low. Image pull through user-mode networking works; registry mirrors and host secrets still require manual setup. | Dev and homelab container workflows are unblocked. | Add Flathub remote and test a non-trivial compose workload if desired. |
| Tailscale/remote access | manual-auth-needed | `Evidence/003-2026-06-20-kvm-functional-parity-sprint/remote-proof.md` — daemon running, status `Logged out.` | Node must be enrolled with `sudo tailscale up` by a human. | Remote access workflows require the user to authenticate. | User runs `sudo tailscale up` and verifies mesh/SSH reachability. |
| Gaming/media baseline | partial | `Evidence/003-2026-06-20-kvm-functional-parity-sprint/gaming-media-proof.md` — Steam/Flatpak/VLC installed; GPU tools present but not meaningfully testable | Flathub remote not configured; GPU/Proton performance cannot be validated inside KVM. | Gaming/media package baseline is present; real performance and controller passthrough need bare-metal validation. | Add Flathub remote; launch Steam in a graphical session; document GPU limitations. |
| AI agent tooling | partial | `Evidence/003-2026-06-20-kvm-functional-parity-sprint/agent-tooling-proof.md` — Node, Python, git, gh, Rust installed; proprietary CLIs tracked | Proprietary AI CLIs (Kimi Code, OpenCode, OpenClaw, Codex, Claude, Gemini) require manual install/auth. | Open-source dev runtimes work; AI agent workflows depend on vendor auth. | Install and authenticate required AI CLIs manually; verify they work inside the replica. |
| Browser profiles / secrets | manual-auth-needed | No evidence artifact | Browser profiles, saved passwords, extensions, and cookies cannot be migrated declaratively; must be recreated or exported/imported manually. | High touch for the user; risk of losing auth sessions. | Define approved export/import process; use password manager / sync; do not copy secrets into the flake. |
| Google/Cloud credentials | manual-auth-needed | No evidence artifact | API keys, service-account keys, `gcloud`/`gsutil` auth, and cloud SDK config require manual re-authentication or approved secret process. | CI/CD, cloud storage, and development workflows depend on these credentials. | Re-authenticate via `gcloud auth login` / secret tooling; store credentials outside the repo. |
| Homelab access | manual-auth-needed | No evidence artifact | SSH keys, Tailscale auth, and any homelab service credentials must be recreated or provisioned through the approved secret process. | Without this, the migrated host cannot reach other homelab devices or services. | Provision SSH keys and Tailscale auth manually; verify reachability to known homelab endpoints. |
| Performance / GPU | out-of-scope-for-KVM | Host baseline in `PROJECT_STATE.yaml` (Mesa, Vulkan, Steam devices) | GPU passthrough and native GPU performance cannot be validated inside a KVM VM without PCI passthrough. | Gaming/ML workloads may behave differently on bare metal; assume risk until real hardware is tested. | Validate on target bare-metal host after migration; keep VM scope limited to functional parity. |
| Backups / rollback | blocked | No evidence artifact | No backup target, rollback procedure, or recovery media configured yet. | Migration without rollback is unsafe. | Define backup target and restore procedure; create NixOS installation media (BL-013). |
| User acceptance | blocked | No evidence artifact | User has not yet used the KVM replica and approved functional parity. | Migration cannot proceed without explicit user sign-off. | User tests replica for daily workflows and approves parity (BL-011). |

## How to use this dashboard

1. Update the **Status** column after each BL slice is verified.
2. Link each proven claim to an artifact under `Evidence/<number>-<date>-<slug>/` and add an entry to `docs/EVIDENCE_LOG.md`.
3. Do not change a row to `proven` or `done` without direct verification inside the KVM replica.
4. Only the user can move **User acceptance** out of `blocked`.
5. When every row is either `proven`, `done`, `manual-auth-needed`, or `out-of-scope-for-KVM`, the dashboard supports a migration proposal — but migration remains blocked until user acceptance is complete.
