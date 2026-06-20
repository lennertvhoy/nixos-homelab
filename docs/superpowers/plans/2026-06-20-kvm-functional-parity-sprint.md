# KVM Functional Parity Sprint (BL-007 through BL-012) Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use `superpowers:subagent-driven-development` (or `superpowers:executing-plans`) to implement this plan task-by-task. The six feature modules below are independent and may be implemented in parallel by separate subagents. The parent agent performs final integration, the single `nixos-rebuild build-vm`, VM boot, inside-VM verification, and StateDD updates.

**Goal:** Move the NixOS KVM replica from “boots + desktop/dev + nested KVM proven” toward “daily-driver functional parity candidate” by implementing rootless containers, Tailscale remote access, gaming/media baseline, agent/dev tooling inventory, reproducible VM launch scripts, and a migration parity dashboard — all proven inside the KVM VM without touching bare metal.

**Architecture:** Keep the flake modular. Each workstream gets its own module under `modules/` or script under `scripts/`. The parent agent imports the new modules in `hosts/ff-nixos-replica-vm/default.nix`, rebuilds the VM once, boots it, and runs the verification commands for every workstream. All evidence goes into `Evidence/003-2026-06-20-kvm-functional-parity-sprint/` (max 12 files).

**Tech Stack:** NixOS 26.05, Home Manager, Nixpkgs stable, QEMU/KVM VM, Podman, Tailscale, Steam/Flatpak, Bash launch scripts.

---

## File Structure

| Path | Responsibility |
|------|----------------|
| `modules/containers/podman.nix` | Rootless Podman, Docker compatibility, `podman-compose`, `buildah`, `skopeo`. |
| `modules/remote/tailscale.nix` | Tailscale daemon, firewall rules for tailnet, manual-auth documentation. |
| `modules/gaming/default.nix` | Steam module/package, Flatpak, media codecs/tools, honest KVM limitations doc. |
| `modules/devtools/agents.nix` | Declarative agent/dev tools + inventory of host-specific AI CLIs and manual-auth notes. |
| `scripts/run-vm-desktop.sh` | Reproducible normal desktop VM launch. |
| `scripts/run-vm-nested.sh` | Reproducible nested-virt launch with `-cpu host`. |
| `scripts/run-vm-ssh.sh` | Reproducible SSH-forwarded launch. |
| `scripts/run-vm-headless.sh` | Optional low-resource/headless launch. |
| `docs/PARITY_MATRIX.md` | Migration go/no-go dashboard with statuses, evidence pointers, gaps, and next actions. |
| `hosts/ff-nixos-replica-vm/default.nix` | Parent-integrated imports for the new modules. |
| `Evidence/003-2026-06-20-kvm-functional-parity-sprint/` | Consolidated evidence folder (max 12 files). |

---

## Task 1: BL-007 — Containers / Podman / Docker parity

**Files:**
- Create: `modules/containers/podman.nix`
- Modify: `hosts/ff-nixos-replica-vm/default.nix` (parent integrates import)

**Requirements:**
- Enable rootless Podman with `virtualisation.containers.enable = true` and `virtualisation.podman.enable = true`.
- Enable Docker compatibility via `virtualisation.podman.dockerCompat = true` (creates `docker` → podman alias).
- Set `virtualisation.podman.defaultNetwork.settings.dns_enabled = true` so compose networking works.
- Add `podman-compose`, `buildah`, `skopeo` to system packages.
- Ensure user `ff` can run rootless containers (Podman handles subuids automatically on NixOS).

**Verification (inside VM):**
```bash
nixos-version
podman --version
podman info
podman run --rm hello-world
docker --version
docker run --rm hello-world
# bind mount proof
mkdir -p /tmp/podman-bind-test && echo hi > /tmp/podman-bind-test/file.txt
podman run --rm -v /tmp/podman-bind-test:/data:Z alpine cat /data/file.txt
# published port proof
podman run -d --rm --name web -p 8080:80 docker.io/library/nginx:alpine
sleep 2 && curl -s http://localhost:8080 | head -n 1
podman stop web
# compose proof
mkdir -p /tmp/podman-compose-test && cd /tmp/podman-compose-test
cat > compose.yaml <<'EOF'
services:
  web:
    image: docker.io/library/nginx:alpine
    ports:
      - "8081:80"
EOF
podman-compose up -d
sleep 2 && curl -s http://localhost:8081 | head -n 1
podman-compose down
```

**Evidence:** `containers-proof.md` with command output and status.

---

## Task 2: BL-008 — Tailscale / private remote-access parity

**Files:**
- Create: `modules/remote/tailscale.nix`
- Modify: `hosts/ff-nixos-replica-vm/default.nix` (parent integrates import)

**Requirements:**
- Add `services.tailscale.enable = true;` and `pkgs.tailscale` to system packages.
- Configure firewall to accept tailnet traffic (`networking.firewall.trustedInterfaces = [ "tailscale0" ];`) and keep `services.openssh.enable = true` as already configured.
- Do **not** embed auth keys or copy host Tailscale state.
- Document the manual activation path in the module comment and in evidence: `sudo tailscale up`, `tailscale status`, etc.

**Verification (inside VM):**
```bash
tailscale --version
systemctl status tailscaled --no-pager
tailscale status  # expected: "Logged out." or "NeedsLogin" / manual-auth-needed
```

**Evidence:** `remote-proof.md` with service status and manual-auth instructions.

---

## Task 3: BL-009 — Gaming / Steam / Flatpak / media baseline parity

**Files:**
- Create: `modules/gaming/default.nix`
- Modify: `hosts/ff-nixos-replica-vm/default.nix` (parent integrates import)

**Requirements:**
- Enable Steam via `programs.steam.enable = true` (this also pulls 32-bit libs and controller udev rules).
- Enable Flatpak via `services.flatpak.enable = true`.
- Add a sensible default remote: `flatpak remote-add --if-not-exists flathub https://flathub.org/repo/flathub.flatpakrepo` (document as post-boot manual step if declarative remote setup is not clean).
- Add media tools: `vlc`, `libva-utils`, `vulkan-tools` (for `glxinfo`/`vulkaninfo` only if safe).
- Document in the module and in evidence that GPU performance, Proton, controller passthrough, and Sunshine/Moonlight cannot be meaningfully validated inside a generic KVM VM.

**Verification (inside VM):**
```bash
flatpak --version
flatpak remotes  # may be empty until flathub is added
# Steam package presence
which steam || command -v steam
# Media tools
vlc --version 2>&1 | head -n 1
vulkaninfo --summary 2>&1 | head -n 5 || true
```

**Evidence:** `gaming-media-proof.md` with package presence and KVM limitation notes.

---

## Task 4: BL-010 — Agent/dev workflow parity inventory and safe install path

**Files:**
- Create: `modules/devtools/agents.nix`
- Modify: `hosts/ff-nixos-replica-vm/default.nix` (parent integrates import)
- Create/update: `docs/PARITY_MATRIX.md` row for agent tooling

**Requirements:**
- Add declarative packages for runtimes already used on the host: `nodejs`, `npm`, `python3`, `git`, `gh`, `rustc`, `cargo`.
- Do **not** copy private configs, auth tokens, or hidden credentials.
- For proprietary AI CLIs (Kimi Code, OpenCode, OpenClaw, Codex CLI, Claude/Gemini CLI), add a documented manual install/auth note rather than embedding unmanaged installers or secrets.
- Add a concise parity matrix row: `installed_declaratively`, `nix_shell_available`, `manual_auth_required`, `blocked`, `intentionally_excluded`.

**Verification (inside VM):**
```bash
node --version
npm --version
python3 --version
git --version
gh --version
rustc --version
cargo --version
```

**Evidence:** `agent-tooling-proof.md` with runtime versions and manual-auth notes.

---

## Task 5: BL-011 — VM launch ergonomics and reproducibility hardening

**Files:**
- Create: `scripts/run-vm-desktop.sh`
- Create: `scripts/run-vm-nested.sh`
- Create: `scripts/run-vm-ssh.sh`
- Create: `scripts/run-vm-headless.sh`

**Requirements:**
- Scripts live in `scripts/` and are executable.
- Each script checks for `./result/bin/run-ff-nixos-replica-vm-vm` and fails clearly if missing, suggesting the build command.
- No stale `/nix/store` paths; rely on the `./result` symlink.
- No bare-metal activation, no destructive actions, no secret handling.
- `run-vm-nested.sh` exports `QEMU_OPTS="-cpu host"` so nested virt works out of the box.
- `run-vm-ssh.sh` forwards host port 2222 to guest port 22.
- `run-vm-desktop.sh` uses SPICE/VNC/graphics suitable for a desktop review.
- `run-vm-headless.sh` uses `-nographic` or minimal memory for low-resource tests.
- Document expected ports and how to avoid collisions in script comments.

**Verification:**
```bash
./scripts/run-vm-nested.sh --help
# Build VM first, then start one script and confirm SSH reachable:
# ssh -p 2222 ff@localhost -o StrictHostKeyChecking=no -o UserKnownHostsFile=/dev/null "nixos-version"
```

**Evidence:** `launch-scripts-proof.md` with script help output and VM access proof.

---

## Task 6: BL-012 — Parity gap matrix and migration dashboard

**Files:**
- Create: `docs/PARITY_MATRIX.md`

**Requirements:**
- Include rows for: desktop/dev parity, nested virtualization, containers, Tailscale/remote access, gaming/media, AI agent tooling, browser/profile/secrets, Google/Cloud credentials, homelab access, performance/GPU, backups/rollback, user acceptance.
- Each row has: status, proof/evidence pointer, remaining gap, migration impact, next action.
- Status values: `done`, `proven`, `partial`, `blocked`, `manual-auth-needed`, `out-of-scope-for-KVM`.
- Make the truth clear: bare-metal migration is blocked until the user explicitly approves after testing. Browser profiles, SSH keys, API keys, and Tailscale auth must be recreated manually or through an approved secret process.

**Evidence:** `parity-matrix-summary.md` (condensed go/no-go summary).

---

## Task 7: Parent integration and verification

**Files:**
- Modify: `hosts/ff-nixos-replica-vm/default.nix` — add imports for the new modules.

**Steps:**
1. Add imports in the host file.
2. Run `python3 scripts/check_state_docs.py --bootstrap-gate`.
3. Run `nix flake check`.
4. Run `nixos-rebuild build-vm --flake .#ff-nixos-replica-vm`.
5. Boot the VM using `./scripts/run-vm-nested.sh` (nested virt not required for this slice, but the script is the reproducible default).
6. Log in via GDM or SSH and run the verification commands for Tasks 1–6.
7. Capture fresh screenshots and command output into `Evidence/003-2026-06-20-kvm-functional-parity-sprint/`.
8. Cleanly shut down the VM when evidence is captured.

---

## Task 8: StateDD updates and final handoff

**Files:**
- Modify: `STATUS.md`, `PROJECT_STATE.yaml`, `NEXT_ACTIONS.md`, `BACKLOG.md`, `WORKLOG.md`, `docs/EVIDENCE_LOG.md`.

**Requirements:**
- Move BL items to `DONE` only if genuinely proven; mark `manual-auth-needed` or `partial` honestly.
- Preserve the hard rule that bare-metal migration is blocked until user-approved functional parity.
- Create precise follow-up backlog items for remaining gaps.
- Commit all changes, push the branch, and produce a final handoff.

---

## Verification Commands (final gate)

```bash
python3 scripts/check_state_docs.py --bootstrap-gate
nix flake check
nixos-rebuild build-vm --flake .#ff-nixos-replica-vm
# boot VM and run per-task inside-VM commands above
```

## Execution Notes

- Do **not** run `nixos-rebuild build-vm` inside subagents; the parent runs the single final build to avoid resource contention and store-path collisions.
- Subagents must not edit `flake.nix` or any file outside their assigned task unless explicitly instructed.
- Subagents must not copy secrets, credentials, or host-specific state.
- Subagents must use `Edit` for incremental changes and `Write` only for new files.
