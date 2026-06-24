# BL-019 Fresh Fedora Host Discovery Summary

## OS / Session / Display
NAME="Fedora Linux"
VERSION="44 (Workstation Edition)"
RELEASE_TYPE=stable
ID=fedora
VERSION_ID=44
VERSION_CODENAME=""
PRETTY_NAME="Fedora Linux 44 (Workstation Edition)"
ANSI_COLOR="0;38;2;60;110;180"
LOGO=fedora-logo-icon
CPE_NAME="cpe:/o:fedoraproject:fedora:44"
DEFAULT_HOSTNAME="fedora"
HOME_URL="https://fedoraproject.org/"
DOCUMENTATION_URL="https://docs.fedoraproject.org/en-US/fedora/f44/"
SUPPORT_URL="https://ask.fedoraproject.org/"
BUG_REPORT_URL="https://bugzilla.redhat.com/"
REDHAT_BUGZILLA_PRODUCT="Fedora"
REDHAT_BUGZILLA_PRODUCT_VERSION=44
REDHAT_SUPPORT_PRODUCT="Fedora"
REDHAT_SUPPORT_PRODUCT_VERSION=44
SUPPORT_END=2027-05-19
VARIANT="Workstation Edition"
VARIANT_ID=workstation

- Kernel: 7.0.12-201.fc44.x86_64
- Session: Desktop= Type=unspecified 

## Hardware (concise)
- CPU: 
- RAM: 30Gi
- GPU: Advanced Micro Devices, Inc. [AMD/ATI] Navi 32 [Radeon RX 7700 XT / 7800 XT] [1002
- Disks:
NAME                                           SIZE TYPE  MOUNTPOINT                          MODEL
zram0                                            8G disk  [SWAP]                              
nvme0n1                                        1.8T disk                                      Lexar SSD NQ790 2TB
├─nvme0n1p1                                    600M part  /boot/efi                           
├─nvme0n1p2                                      2G part  /boot                               
└─nvme0n1p3                                    1.8T part                                      
  └─luks-e97ea852-3f37-432a-aa8f-56b3419656d4  1.8T crypt /var/lib/containers/storage/overlay 

## Nix
- nix: nix (Nix) 2.34.7
- flake support: present

## Dev Runtimes & CLI
- git: git version 2.54.0
- gh: gh version 2.94.0 (2026-06-11)
- python3: Python 3.14.5
- node: v22.22.2
- npm: 10.9.7
- rust: rustc 1.96.0 (ac68faa20 2026-05-25)
- go: not found

## Containers / Virtualization
- podman: podman version 5.8.2
- docker: not found
- libvirtd: inactive
not active
- virsh: 12.0.0
- kvm: unknown

## Network / Remote / Admin
- tailscale: 1.98.4
- tailscaled: active
- ssh: OpenSSH_10.2p1, OpenSSL 3.5.7 9 Jun 2026

## Flatpak Apps (count and list)
- count: 32
com.github.KRTirtho.Spotube
com.github.flxzt.rnote
com.github.jeromerobert.pdfarranger
com.heroicgameslauncher.hgl
com.mattjakeman.ExtensionManager
com.pokemmo.PokeMMO
com.rustdesk.RustDesk
com.stremio.Stremio
com.usebottles.bottles
io.github.antimicrox.antimicrox
io.github.josephmawa.Bella
io.github.kolunmi.Bazaar
io.github.ryubing.Ryujinx
io.missioncenter.MissionCenter
it.mijorus.gearlever
md.obsidian.Obsidian
net.davidotek.pupgui2
net.kuribo64.melonDS
net.lutris.Lutris
net.pcsx2.PCSX2
org.DolphinEmu.dolphin-emu
org.azahar_emu.Azahar
org.duckstation.DuckStation
org.ferdium.Ferdium
org.flycast.Flycast
org.libretro.RetroArch
org.mamedev.MAME
org.onlyoffice.desktopeditors
org.pegasus_frontend.Pegasus
org.ppsspp.PPSSPP
org.prismlauncher.PrismLauncher
org.scummvm.ScummVM

## Gaming / Media
- steam: 
- gamescope: /usr/bin/gamescope
- vlc: /usr/bin/vlc

## Shell / Terminal / Ergonomics
- shell: /bin/bash
- ghostty: /usr/bin/ghostty
- starship: /home/ff/.local/bin/starship
- fzf: /home/linuxbrew/.linuxbrew/bin/fzf
- zoxide: /home/linuxbrew/.linuxbrew/bin/zoxide
- tmux: /usr/bin/tmux
- zellij: /home/linuxbrew/.linuxbrew/bin/zellij
- font families (first 40): Adwaita Mono,Adwaita Sans,C059,Caladea,Cantarell,Cantarell,Cantarell Extra Bold,Cantarell,Cantarell Light,Cantarell,Cantarell Thin,Carlito,Comfortaa,Comfortaa,Comfortaa Light,Comfortaa,Comfortaa Medium,Comfortaa,Comfortaa SemiBold,D050000L,Droid Arabic Kufi,Droid Sans,Droid Sans Armenian,Droid Sans Devanagari,Droid Sans Ethiopic,Droid Sans Fallback,Droid Sans Georgian,Droid Sans Hebrew,Droid Sans Japanese,Droid Sans Tamil,Droid Sans Thai,FreeSans,JetBrains Mono,JetBrains Mono,JetBrains Mono ExtraBold,JetBrains Mono,JetBrains Mono ExtraLight,JetBrains Mono,JetBrains Mono Light,JetBrains Mono,JetBrains Mono Medium,JetBrains Mono,JetBrains Mono SemiBold,JetBrains Mono,JetBrains Mono Thin,Jomolhari,Latin Modern Math,Latin Modern Mono Caps,LM Mono Caps 10,Latin Modern Mono Light Cond,LM Mono Light Cond 10,Latin Modern Mono Light,LM Mono Light 10,Latin Modern Mono,LM Mono 10,Latin Modern Mono,LM Mono 12,unknown

## Drift vs Old Assumptions
- dnf: dnf5 version 5.4.2.1
not found
- rpm package count: 3768
- GNOME text scaling: 1.25
