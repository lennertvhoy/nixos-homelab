# Parity Matrix Summary (BL-012)

**Date:** 2026-06-20
**Evidence folder:** `Evidence/003-2026-06-20-kvm-functional-parity-sprint/`

## Closure summary per workstream

| BL | Workstream | Status |
|---|---|---|
| BL-007 | Containers / Podman / Docker compat | **proven** |
| BL-008 | Tailscale / private remote access | **manual-auth-needed** |
| BL-009 | Gaming / Steam / Flatpak / media baseline | **partial** |
| BL-010 | Agent / dev workflow parity inventory | **partial** |
| BL-011 | VM launch ergonomics / reproducibility | **proven** |
| BL-012 | Parity gap matrix / migration dashboard | **proven** |

## Migration go / no-go

- **Go items (proven in KVM):** desktop/dev, nested virtualization, containers,
  VM launch ergonomics, parity dashboard.
- **Manual-auth-needed items:** Tailscale, browser profiles/secrets,
  Google/Cloud credentials, homelab access.
- **Partial items:** gaming/media baseline (packages present, GPU untestable),
  agent tooling (open-source runtimes present, proprietary CLIs need auth).
- **Blocked items:** backups/rollback, user acceptance.

## Migration verdict

**Still blocked.** Bare-metal migration cannot proceed until:

1. The user tests the KVM replica and approves functional parity.
2. Manual-auth items (Tailscale, browser profiles, cloud/homelab credentials)
   are resolved through the approved secret process.
3. A backup/rollback plan and NixOS installation media exist.

The replica is now a credible daily-driver parity candidate for non-GPU,
container-based, and remote-access workflows, but it is not yet approved for
migration.
