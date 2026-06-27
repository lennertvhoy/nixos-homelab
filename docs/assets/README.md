# Documentation Assets

This directory holds screenshots and other non-text artifacts used by the documentation and evidence records. Keep it small, honest, and reviewable.

- Directory: `docs/assets/`
- Repository: `/home/ff/Documents/Projects/nixos-homelab`
- Evidence root: `Evidence/`

---

## Where screenshots belong

- **Release evidence** belongs under `Evidence/YYYYMMDD-persistent-virt-manager-vm/` (or the backlog-specific evidence directory), not under `docs/assets/`.
- **Documentation illustrations** may live under `docs/assets/` when they are referenced from markdown files.
- **Do not commit** personal information, serial numbers, QR codes, passwords, or auth tokens in any image.

---

## Naming convention

Use descriptive, sortable names:

```
gdm-login-20260627.png
desktop-terminal-20260627.png
lennert-doctor-text-20260627.png
lennert-doctor-json-20260627.png
timedatectl-status-20260627.png
vm-persistent-status-20260627.png
test-vm-boot-log-20260627.txt
```

Include the date so multiple release rounds do not overwrite each other. Use `kebab-case` and avoid spaces.

---

## Compression

Before committing:

1. Resize screenshots so the longest edge is at most 1920 px.
2. Compress PNGs with a tool such as `oxipng`, `pngquant`, or an image editor.
3. Prefer PNG for user interfaces; use JPEG only for photos where lossy compression is acceptable.
4. Keep individual files under 500 KB when possible.

Example workflow:

```bash
# Resize and compress a screenshot
convert gdm-login.png -resize 1920x1080> gdm-login-small.png
oxipng -o 4 gdm-login-small.png
mv gdm-login-small.png gdm-login-20260627.png
```

---

## What not to commit

- Pre-release or duplicate screenshots.
- Screenshots with your personal browser tabs, notifications, or wallpaper if they differ from the stock configuration.
- Large video recordings unless explicitly requested for a specific evidence item.
- Binary files unrelated to documentation or evidence.

---

## Expected screenshots for a release

For each release, capture at least:

1. GDM login screen with the current date/time visible.
2. GNOME desktop after login.
3. Terminal showing the starship prompt.
4. `lennert-doctor` text output.
5. `lennert-doctor --json` output (as text or formatted JSON).
6. `timedatectl status` output.
7. `make vm-persistent-status` output from the host.
8. `make test-vm-boot` success log.

Place these in the appropriate `Evidence/` subdirectory and reference them from `docs/RELEASE.md` and `WORKLOG.md`.

---

## Referencing assets from docs

Use relative paths from the markdown file:

```markdown
![GDM login screen](../assets/gdm-login-20260627.png)
```

For evidence records, link to the evidence directory:

```markdown
See [Evidence/20260627-persistent-virt-manager-vm/](../Evidence/20260627-persistent-virt-manager-vm/).
```

---

## Maintenance

Periodically review `docs/assets/` and old `Evidence/` directories. Remove obsolete screenshots that no longer match the current system or documentation.
