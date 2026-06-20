# Docs Summary: Shareable NixOS Edition Reframe

**Date:** 2026-06-20

## New and updated documentation

### README.md
- Rewritten from a StateDD template/migration intro to a product README.
- Answers the 12 required questions: what, who, why, what to try, build, run, nested-virt, included, excluded, manual auth, unfinished, bare-metal guard.
- Includes `make` targets and script references.
- Tone is confident but honest; no fake completeness.

### docs/PRODUCT_VISION.md (new)
- One-sentence goal, what this is / is not, guiding principles, target audience, success criteria, current stage.

### docs/SHAREABILITY_MATRIX.md (new)
- Four categories: Shareable now, Manual/private, Partial/later, Guarded.
- Maps each category to evidence or next steps.

### docs/SECRETS_AND_PERSONAL_STATE.md (new)
- Lists what never belongs in the repo.
- Explains how private state can be added safely (sops-nix, separate private repo, manual setup).
- Includes a `git grep` verification command.

### docs/TRY_IT_IN_KVM.md (new)
- Prerequisites, quick start, step-by-step build/run/SSH/nested-virt guide.
- Inside-VM checks and troubleshooting.

### docs/PARITY_MATRIX.md (updated)
- Header now says "Functional Feature Dashboard" instead of "Migration Dashboard".
- Migration language replaced with shareability / bare-metal guard language.
- Matrix columns and rows preserved; evidence pointers intact.

### StateDD files (updated)
- `STATUS.md`, `PROJECT_STATE.yaml`, `NEXT_ACTIONS.md`, `BACKLOG.md`, `docs/EVIDENCE_LOG.md` all updated to reflect the shareable NixOS Edition framing.

## Verification

All Markdown files render without syntax errors. `python3 scripts/check_state_docs.py --bootstrap-gate` will be run as part of this session.
