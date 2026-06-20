# BL-007–BL-012 Sprint Preflight

**Date:** 2026-06-20
**Repo:** `/home/ff/Documents/Projects/nixos-homelab`
**Branch:** `bl007-012-kvm-functional-parity-sprint`
**Remote:** `https://github.com/lennertvhoy/nixos-homelab.git`
**HEAD at start:** `eacddd526a1c1ce3467cf6f9ddcda08ef83e1a98`
**Evidence folder:** `/home/ff/Documents/Projects/nixos-homelab/Evidence/003-2026-06-20-kvm-functional-parity-sprint/`

## Prior Baseline

- BL-005 desktop/dev parity: accepted-pending-human-review.
- BL-006 nested virtualization parity: closure-grade accepted.
- BL-006 caveat: nested KVM requires launching the replica VM with `QEMU_OPTS="-cpu host"`.

## Starting Hygiene

```text
$ git status --short
(no output — clean worktree)

$ git branch --show-current
bl007-012-kvm-functional-parity-sprint

$ git log --oneline -1
eacddd5 BL-006 follow-up: mark VM stopped after evidence capture
```

## Sprint Plan

Implement and prove inside the KVM replica:

1. BL-007 — rootless Podman + Docker compatibility.
2. BL-008 — Tailscale service + manual-auth path.
3. BL-009 — Steam / Flatpak / media baseline + KVM limitation notes.
4. BL-010 — Agent/dev runtime parity inventory + safe install notes.
5. BL-011 — Reproducible VM launch scripts.
6. BL-012 — Parity gap matrix / migration dashboard.

All evidence is consolidated in this folder. Maximum 12 files total.

## Hard Rules for This Sprint

- Bare-metal migration is forbidden.
- `nixos-anywhere` is forbidden.
- No secrets, credentials, SSH keys, browser profiles, API keys, tokens, `.env` files, or private registries may be copied.
- Only functional parity inside the KVM replica is in scope.
