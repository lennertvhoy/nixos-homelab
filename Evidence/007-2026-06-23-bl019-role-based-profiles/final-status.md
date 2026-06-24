# BL-019 Role-Based Profiles — Final Status

## Scope
Implement composable, opt-in role profiles for the shareable NixOS Edition and
refresh the Fedora host inventory to avoid building profiles around a stale snapshot.

## Changed files
- `modules/profiles/default.nix`
- `modules/profiles/base.nix` (new)
- `modules/profiles/desktop.nix` (rewritten)
- `modules/profiles/developer.nix` (rewritten)
- `modules/profiles/ai-workstation.nix` (new)
- `modules/profiles/trainer.nix` (new)
- `modules/profiles/homelab-admin.nix` (new)
- `modules/profiles/gaming-media.nix` (rewritten)
- `modules/profiles/vm-kvm-parity.nix` (new)
- `modules/desktop/gnome.nix` (gated by `profiles.desktop`)
- `modules/devtools/common.nix` (gated by `profiles.developer`)
- `modules/devtools/agents.nix` (gated by `profiles.developer`)
- `modules/gaming/default.nix` (gated by `profiles.gaming-media`)
- `modules/virtualization/kvm.nix` (gated by `profiles.vm-kvm-parity`)
- `hosts/ff-nixos-replica-vm/default.nix` (uses new profile options)
- `scripts/bootstrap.sh` (new)
- `docs/PROFILES.md` (rewritten)
- `STATUS.md`
- `NEXT_ACTIONS.md`
- `BACKLOG.md`
- `PROJECT_STATE.yaml`
- `WORKLOG.md`

## Validation results
- `python3 scripts/check_state_docs.py --bootstrap-gate` — PASSED
- `nix flake check` — PASSED
- `make test-fast` — PASSED (21/21)
- `make build-vm` — PASSED
- `make test-vm-boot` — PASSED (9/9)

## Remaining gaps / risks
- GPU/gaming/AI parity cannot be proven inside KVM without passthrough.
- Proprietary AI CLIs require manual install and authentication.
- Ollama model downloads are on-demand and can be large.
- Profile-specific dconf/GNOME settings and per-profile CI coverage are future work.

## Evidence files
- `discovery-summary.md` — concise refreshed Fedora host inventory
- `discovery-transcript.txt` — raw command transcript
- `check-state-docs.txt` — StateDD hygiene check output
- `nix-flake-check.txt` — flake evaluation output
- `test-fast.txt` — host-side smoke test output
- `test-vm-boot.txt` — VM boot test output
