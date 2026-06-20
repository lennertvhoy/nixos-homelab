# Accessibility and Readability Defaults

The NixOS Edition aims to be usable by default and offers a path toward stronger accessibility options. This document describes the current state and planned improvements.

## Current defaults

- GNOME desktop with dark theme.
- Noto fonts and monospace coding fonts installed.
- Keyboard layout defaults to Belgian (`be`) in `time.timeZone`/`i18n` can be adjusted per host.
- Locale defaults to `en_US.UTF-8`; Dutch (`nl_NL.UTF-8`) can be added.

## Planned options

| Option | How it helps | Status |
|---|---|---|
| Larger terminal font | Easier reading for presentations or low vision | Not yet a default; set manually in Ghostty/GNOME Terminal |
| High contrast theme | Better visibility | Available in GNOME Settings → Accessibility → Seeing |
| Reduced animations | Less motion, better focus | Available in GNOME Settings → Accessibility → Seeing |
| Read-aloud / TTS | Screen reading for text | `espeak` or `speech-dispatcher` can be added |
| Screen magnifier | Enlarge screen region | Available in GNOME Settings → Accessibility → Seeing |
| Keyboard-only usability | Full GNOME keyboard navigation | Partial; shortcuts configurable |
| Belgian keyboard default | Matches Lennert's hardware | Configured per host |
| Dutch/English language choices | User preference | Add locales in host config |

## How to adjust now

### Terminal font size

In Ghostty or GNOME Terminal, increase the font size with `Ctrl++` or in Preferences.

### GNOME accessibility

Open Settings → Accessibility. Options include:

- Seeing: High Contrast, Large Text, Magnifier, Screen Reader
- Typing: Sticky Keys, Slow Keys, Bounce Keys
- Pointing: Mouse Keys

### Locale

Edit the host config:

```nix
i18n.defaultLocale = "en_US.UTF-8";
i18n.extraLocaleSettings = {
  LC_MESSAGES = "en_US.UTF-8";
  LC_TIME = "nl_NL.UTF-8";
};
console.keyMap = "be-latin1";
services.xserver.xkb.layout = "be";
```

## Future work

- Add an `accessibility` profile or option set in `modules/profiles/default.nix`.
- Pre-install `espeak` and a screen-reader bridge.
- Provide a one-command toggle for larger fonts and high contrast.
- Document keyboard-only workflows for GNOME.
