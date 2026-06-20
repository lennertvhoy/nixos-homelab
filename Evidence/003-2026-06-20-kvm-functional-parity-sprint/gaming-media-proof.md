# BL-009 Gaming / Steam / Flatpak / Media Baseline Parity Proof

**Date:** 2026-06-20
**System:** `ff-nixos-replica-vm` (NixOS 26.05 KVM guest)
**Access:** SSH `ff@localhost:2222`

## Package / module presence

```text
$ flatpak --version
Flatpak 1.16.6

$ command -v steam
/run/current-system/sw/bin/steam

$ vlc --version 2>&1 | head -n 1
VLC version 3.0.23 Vetinari (3.0.23-2)
```

Steam, Flatpak, and VLC are installed and available on PATH.

## Flatpak remotes

```text
$ flatpak remotes
error: While opening repository /var/lib/flatpak/repo: opening repo: opendir(/var/lib/flatpak/repo): No such file or directory
```

The Flatpak service is enabled but no remotes are configured yet. Add the
default Flathub remote manually with:

```bash
flatpak remote-add --if-not-exists flathub https://flathub.org/repo/flathub.flatpakrepo
```

## GPU diagnostic tools (KVM limitations expected)

```text
$ glxinfo -B 2>&1 | head -n 5
Error: unable to open display

$ vulkaninfo --summary 2>&1 | head -n 15
WARNING: [Loader Message] Code 0 : terminator_CreateInstance: Received return code -9 ...
'DISPLAY' environment variable not set... skipping surface info
...
==========
VULKANINFO
==========
Vulkan Instance Version: 1.4.341
```

`glxinfo` cannot open a display over SSH, and `vulkaninfo` falls back to
software/Lavapipe reporting because there is no physical GPU in the generic KVM
configuration. The tools themselves are present.

## KVM limitations documented

- AMD GPU performance and Proton performance cannot be meaningfully validated
  inside a generic KVM VM without GPU passthrough.
- Sunshine / Moonlight Wayland streaming behavior is not validated here.
- Game controller USB / Bluetooth passthrough is not validated here.
- Steam runtime / package presence is the realistic proof target for this slice.

## Conclusion

BL-009 is **partial**. The Steam, Flatpak, and media packages are installed and
available, but GPU-dependent validation is not meaningful inside this KVM
configuration. Adding Flathub and launching Steam require a graphical session
and human review.
