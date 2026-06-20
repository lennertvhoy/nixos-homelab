# Shareable NixOS Edition Value Foundation — Implementation Plan

> **For agentic workers:** This is a directive implementation slice for BL-015. The design was provided by Lennert as a hard directive; this plan records the concrete execution steps.

**Goal:** Add all 17 identified value features to the backlog and implement the highest-leverage foundation (command suite, safety guardrails, docs portal, profile structure, supporting docs, VM test foundation).

**Architecture:** Keep the flake-first NixOS approach; add a small POSIX/Bash command suite under `scripts/bin/` and a NixOS module that installs it into the VM profile. Add Makefile guards that require a human-created approval file for dangerous targets. Add a Python-based local docs portal and a VM smoke test script. Document larger features as foundation docs with clear next steps.

**Tech Stack:** NixOS 26.05 flakes, Bash/POSIX shell, Python 3 http.server, make.

---

### Task 1: Backlog expansion

**Files:**
- Modify: `BACKLOG.md`
- Modify: `NEXT_ACTIONS.md`

**Steps:**
- [ ] Add BL-015 through BL-031 backlog items covering all 17 value features.
- [ ] Mark BL-015 as the foundation implementation slice.
- [ ] Update `NEXT_ACTIONS.md` to reflect BL-015 as the active P0 item and list immediate next actions.

---

### Task 2: Command suite scripts

**Files:**
- Create: `scripts/bin/lennert-system-about`
- Create: `scripts/bin/lennert-doctor`
- Create: `scripts/bin/lennert-hw-scan`
- Create: `scripts/bin/lennert-first-run`

**Steps:**
- [ ] Write `lennert-system-about` with `--help` and default output: product name, NixOS version, flake host, enabled modules, docs/commands, manual/private reminders.
- [ ] Write `lennert-doctor` with `--help` and checks for flake health, NixOS generation, internet, disk, Podman, Tailscale, gh auth, Flatpak/Flathub, Steam/GPU/Vulkan, SSH, backup status, bare-metal guard. Use OK/WARN/MANUAL/BLOCKED.
- [ ] Write `lennert-hw-scan` with `--help` and safe non-secret hardware facts: CPU virtualization, GPU, memory, disks, network, Bluetooth, audio, display, battery/laptop hints. No serial numbers.
- [ ] Write `lennert-first-run` with `--help` and `--dry-run`. Guide through git config, gh auth, tailscale up, flathub setup, ssh-keygen, browser/AI auth notes, timezone/keyboard/language checks. Never store secrets.
- [ ] Make all scripts executable and use `set -euo pipefail`.

---

### Task 3: NixOS module for command suite

**Files:**
- Create: `modules/lennert-cli/default.nix`
- Modify: `hosts/ff-nixos-replica-vm/default.nix`

**Steps:**
- [ ] Create module that copies `scripts/bin/` into a package and adds it to `environment.systemPackages`.
- [ ] Import the module in the replica host.
- [ ] Add any required dependencies (e.g., `pciutils`, `usbutils`) already present or include them.

---

### Task 4: Makefile safety guardrails

**Files:**
- Modify: `Makefile`
- Create: `.human-approved-baremetal` (documented only; never committed)

**Steps:**
- [ ] Add `switch`, `install-baremetal`, `format-disk` targets that refuse by default and print why.
- [ ] Add approval-file check: if `.human-approved-baremetal` exists, the target may print next steps but still not perform destructive actions.
- [ ] Keep existing safe targets unchanged.
- [ ] Update `make help`.

---

### Task 5: Local docs portal

**Files:**
- Create: `scripts/serve-docs.py`
- Modify: `Makefile`
- Create: `docs/LOCAL_DOCS_PORTAL.md`

**Steps:**
- [ ] Write Python script to serve `docs/` on `127.0.0.1:8088` with directory index and Markdown-friendly navigation.
- [ ] Add `make docs-portal` target.
- [ ] Add documentation page explaining how to start and use the portal.

---

### Task 6: Role profile foundation

**Files:**
- Create: `modules/profiles/default.nix`
- Create: `docs/PROFILES.md`
- Modify: `hosts/ff-nixos-replica-vm/default.nix` (import profile module)

**Steps:**
- [ ] Design a NixOS module that accepts `lennertnixos.profile` option with values `minimal`, `daily-desktop`, `developer`, `ai-agent-workstation`, `trainer`, `homelab-admin`, `gaming-media`.
- [ ] Implement `developer` and `homelab-admin` package groupings as safe, bounded defaults.
- [ ] Leave other profiles as stubs that do not break builds.
- [ ] Document the profile design and how to extend it.

---

### Task 7: Supporting value docs

**Files:**
- Create: `docs/BACKUP_AND_ROLLBACK.md`
- Create: `docs/SECRET_ONBOARDING.md`
- Create: `docs/DATA_SYNC_AND_FILES.md`
- Create: `docs/TRAINER_MODE.md`
- Create: `docs/HOMELAB_ADMIN_MODE.md`
- Create: `docs/AI_WORKSTATION_MODE.md`
- Create: `docs/ACCESSIBILITY.md`
- Create: `docs/COMMANDS.md`
- Create: `docs/TESTING.md`

**Steps:**
- [ ] Write each doc as a foundation document with current status, recommendations, and next steps.
- [ ] Keep claims honest; mark unimplemented parts as `QUEUED` or `PARTIAL`.
- [ ] Cross-reference the command suite and other docs.

---

### Task 8: VM test suite foundation

**Files:**
- Create: `scripts/test-vm-smoke.sh`
- Modify: `Makefile` (add `test-vm-smoke` target)
- Modify: `docs/TESTING.md`

**Steps:**
- [ ] Write host-side test script that validates launch scripts `--help`/existence, Makefile guardrails, and optionally boots the VM for bounded checks.
- [ ] Add `make test-vm-smoke` target.
- [ ] Run it locally and capture results.

---

### Task 9: StateDD updates

**Files:**
- Modify: `STATUS.md`
- Modify: `PROJECT_STATE.yaml`
- Modify: `PROJECT_DNA.yaml`
- Modify: `PROJECT_ADAPTER.yaml`
- Modify: `WORKLOG.md`
- Modify: `docs/EVIDENCE_LOG.md`

**Steps:**
- [ ] Update `STATUS.md` with current slice snapshot.
- [ ] Update `PROJECT_STATE.yaml` with new capabilities, active problems, and runtime identity.
- [ ] Update `PROJECT_DNA.yaml` if product capabilities changed (command suite, profiles, docs portal).
- [ ] Update `PROJECT_ADAPTER.yaml` with new workflow commands.
- [ ] Append to `WORKLOG.md`.
- [ ] Add `EV-2026-06-20-005` to `docs/EVIDENCE_LOG.md`.

---

### Task 10: Verification

**Commands:**
- `python3 scripts/check_state_docs.py --bootstrap-gate`
- `nix flake check`
- `nix run nixpkgs#nixos-rebuild -- build-vm --flake .#ff-nixos-replica-vm`
- `make check`
- `make build-vm`
- `make switch` (must refuse)
- `make install-baremetal` (must refuse)
- `make format-disk` (must refuse)
- Host-side command tests: `lennert-system-about --help`, `lennert-system-about`, etc.
- VM boot and inside-VM command tests.
- `make test-vm-smoke`.

---

### Task 11: Evidence capture and git closure

**Files:**
- Create evidence files under `Evidence/005-2026-06-20-shareable-edition-value-foundation/` (max 12 files).

**Steps:**
- [ ] Capture command outputs, guardrail proofs, VM smoke proof, build/test summaries.
- [ ] Commit all changes with clear messages.
- [ ] Push to GitHub.
- [ ] End with clean worktree.
