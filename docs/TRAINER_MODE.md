# Trainer / Classroom Mode

A future profile for presenting, recording, and running student-safe demos. This document is a foundation spec; the full implementation is queued.

## Goals

- Make it easy to present the NixOS Edition to an audience or classroom.
- Provide screen recording and annotation tools.
- Keep a demo-reset path so the system returns to a known state.
- Include networking/packet tools for live labs.

## Planned tools

| Category | Tools |
|---|---|
| Presentation | OBS Studio, simple screen recorder |
| Annotation | Pencil, Rnote, or similar |
| Terminal readability | Large GNOME terminal profile, `lennert-first-run` timezone/keyboard checks |
| Packet / networking | `nmap`, `tcpdump`, `wireshark` (or `tshark`), `iperf3` |
| Demo reset | Script to reset home directory state, containers, and Tailscale logout |
| Sandbox | Podman containers for student exercises |
| Notes | Local Markdown notes in `~/Documents/Classroom` |

## Example labs

1. **Build the VM** — students run `make build-vm && make run-vm` and log in.
2. **Container basics** — run `podman run hello-world` and inspect images.
3. **Declarative config** — change a GNOME setting in the flake and rebuild.
4. **Network scan** — use `nmap` on a safe local network segment.

## Demo reset script (planned)

A future `lennert-demo-reset` script will:

- Remove transient containers and images.
- Clear browser sessions (if a test profile is used).
- Reset Tailscale to logged-out state.
- Restore a known home-directory snapshot.

## Current status

- Profile stub exists as `trainer` in `modules/profiles/default.nix`.
- No packages are added yet.
- Next step: install OBS and annotation tools, then add the demo reset script.
