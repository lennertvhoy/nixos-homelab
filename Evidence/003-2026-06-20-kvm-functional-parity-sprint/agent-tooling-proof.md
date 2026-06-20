# BL-010 Agent / Dev Workflow Parity Proof

**Date:** 2026-06-20
**System:** `ff-nixos-replica-vm` (NixOS 26.05 KVM guest)
**Access:** SSH `ff@localhost:2222`

## Declarative runtimes

```text
$ node --version
v24.15.0

$ npm --version
11.12.1

$ python3 --version
Python 3.13.13

$ git --version
git version 2.54.0

$ gh --version
gh version 2.93.0 (nixpkgs)

$ rustc --version
rustc 1.95.0 (59807616e 2026-04-14)

$ cargo --version
cargo 1.95.0 (f2d3ce0bd 2026-03-21)
```

Node.js, npm, Python 3, git, GitHub CLI, and the Rust toolchain are installed
declaratively.

## Proprietary AI CLIs

These tools are intentionally **not** installed or authenticated in the flake:

| Tool | Status | Note |
|------|--------|------|
| Kimi Code | manual-auth-required | Proprietary; not in nixpkgs. Install via vendor channels. |
| OpenCode | manual-auth-required | May be installable via npm/pip; auth token required at runtime. |
| OpenClaw | manual-auth-required | May be installable via npm/pip; auth token required at runtime. |
| Codex CLI (OpenAI) | manual-auth-required | May be installable via npm; auth token required at runtime. |
| Claude Code | manual-auth-required | Proprietary; auth token required. |
| Gemini CLI | manual-auth-required | Proprietary; auth token required. |

No proprietary auth tokens, browser profiles, or hidden credentials are
copied into the repository.

## Conclusion

BL-010 is **partial**. Common open-source dev runtimes are installed and
working. Proprietary AI CLIs require manual installation and authentication
and are tracked as `manual-auth-needed` in the parity matrix.
