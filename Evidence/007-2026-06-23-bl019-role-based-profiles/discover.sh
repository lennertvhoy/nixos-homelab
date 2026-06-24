#!/usr/bin/env bash
# BL-019 fresh Fedora host discovery pass — read-only
set -euo pipefail
OUTDIR="$(cd "$(dirname "$0")" && pwd)"
TRANS="$OUTDIR/discovery-transcript.txt"
SUMMARY="$OUTDIR/discovery-summary.md"

echo "Discovery started at $(date -Iseconds)" > "$TRANS"
echo "Host: $(hostname)" >> "$TRANS"
echo "" >> "$TRANS"

run() {
  echo "=== $* ===" >> "$TRANS"
  "$@" >> "$TRANS" 2>&1 || echo "(exit $? - continuing)" >> "$TRANS"
  echo "" >> "$TRANS"
}

# OS / kernel / session / display
run cat /etc/os-release
run uname -a
run loginctl show-session "$(loginctl | grep -m1 "$(whoami)" | awk '{print $1}')" -p Type -p Desktop -p Display 2>/dev/null || run echo "session info unavailable"

# Hardware overview
run lscpu
run free -h
run lsblk -o NAME,SIZE,TYPE,MOUNTPOINT,MODEL
run lspci -k | grep -Ei 'vga|3d|display|audio|network|ethernet' || true

# Nix
run nix --version
run nix flake --help 2>&1 | head -n 5 || true

# Dev tooling
run git --version
run gh --version
run python3 --version
run python3 -m pip --version 2>/dev/null || true
run node --version
run npm --version
run rustc --version 2>/dev/null || true
run cargo --version 2>/dev/null || true
run go version 2>/dev/null || true

# Containers / virt
run podman --version
run podman info --format json 2>/dev/null | jq -r '{rootless: .host.security.rootless, pasta: .host.pasta, pasta_support: .host.pasta_support, machine: .host.machine}' 2>/dev/null || true
run docker --version 2>/dev/null || true
run systemctl is-active libvirtd 2>/dev/null || true
run virsh --version 2>/dev/null || true
run kvm-ok 2>/dev/null || true

# Network / remote / admin
run tailscale --version 2>/dev/null || true
run systemctl is-active tailscaled 2>/dev/null || true
run ssh -V 2>&1 || true
run ip -brief addr

# Flatpak
run flatpak --version
run flatpak list --app --columns=application,version

# Gaming / media
run steam --version 2>/dev/null || true
run which gamescope 2>/dev/null || true
run which proton 2>/dev/null || true
run which vlc 2>/dev/null || true

# Shell / terminal / fonts
run echo "SHELL=$SHELL"
run which ghostty 2>/dev/null || true
run which starship 2>/dev/null || true
run which fzf 2>/dev/null || true
run which zoxide 2>/dev/null || true
run which tmux 2>/dev/null || true
run which zellij 2>/dev/null || true
run fc-list : family | sort -u | head -n 40 || true

# Drift indicators vs old assumptions
run dnf --version | head -n 1
run rpm -qa | wc -l
run gsettings get org.gnome.desktop.interface text-scaling-factor 2>/dev/null || true
run gsettings get org.gnome.desktop.interface gtk-theme 2>/dev/null || true

echo "Discovery finished at $(date -Iseconds)" >> "$TRANS"

# Build concise summary
cat > "$SUMMARY" <<'EOF'
# BL-019 Fresh Fedora Host Discovery Summary

## OS / Session / Display
EOF
cat /etc/os-release >> "$SUMMARY"
echo "" >> "$SUMMARY"
echo "- Kernel: $(uname -r)" >> "$SUMMARY"
echo "- Session: $(loginctl show-session "$(loginctl | grep -m1 "$(whoami)" | awk '{print $1}')" -p Type -p Desktop 2>/dev/null | tr '\n' ' ')" >> "$SUMMARY"

cat >> "$SUMMARY" <<'EOF'

## Hardware (concise)
EOF
echo "- CPU: $(grep -m1 '^Model name' /proc/cpuinfo | cut -d: -f2 | xargs)" >> "$SUMMARY"
echo "- RAM: $(free -h | awk '/^Mem:/ {print $2}')" >> "$SUMMARY"
echo "- GPU: $(lspci -nn | grep -Ei 'vga|3d|display' | head -n1 | cut -d: -f3 | xargs || echo 'unknown')" >> "$SUMMARY"
echo "- Disks:" >> "$SUMMARY"
lsblk -o NAME,SIZE,TYPE,MOUNTPOINT,MODEL | grep -v '^loop' >> "$SUMMARY" || true

cat >> "$SUMMARY" <<'EOF'

## Nix
EOF
echo "- nix: $(nix --version 2>/dev/null || echo 'not found')" >> "$SUMMARY"
echo "- flake support: $(nix flake --help >/dev/null 2>&1 && echo 'present' || echo 'unknown')" >> "$SUMMARY"

cat >> "$SUMMARY" <<'EOF'

## Dev Runtimes & CLI
EOF
echo "- git: $(git --version 2>/dev/null || echo 'not found')" >> "$SUMMARY"
echo "- gh: $(gh --version 2>/dev/null | head -n1 || echo 'not found')" >> "$SUMMARY"
echo "- python3: $(python3 --version 2>/dev/null || echo 'not found')" >> "$SUMMARY"
echo "- node: $(node --version 2>/dev/null || echo 'not found')" >> "$SUMMARY"
echo "- npm: $(npm --version 2>/dev/null || echo 'not found')" >> "$SUMMARY"
echo "- rust: $(rustc --version 2>/dev/null || echo 'not found')" >> "$SUMMARY"
echo "- go: $(go version 2>/dev/null || echo 'not found')" >> "$SUMMARY"

cat >> "$SUMMARY" <<'EOF'

## Containers / Virtualization
EOF
echo "- podman: $(podman --version 2>/dev/null || echo 'not found')" >> "$SUMMARY"
echo "- docker: $(docker --version 2>/dev/null || echo 'not found')" >> "$SUMMARY"
echo "- libvirtd: $(systemctl is-active libvirtd 2>/dev/null || echo 'not active')" >> "$SUMMARY"
echo "- virsh: $(virsh --version 2>/dev/null || echo 'not found')" >> "$SUMMARY"
echo "- kvm: $(kvm-ok 2>/dev/null || echo 'unknown')" >> "$SUMMARY"

cat >> "$SUMMARY" <<'EOF'

## Network / Remote / Admin
EOF
echo "- tailscale: $(tailscale --version 2>/dev/null | head -n1 || echo 'not found')" >> "$SUMMARY"
echo "- tailscaled: $(systemctl is-active tailscaled 2>/dev/null || echo 'not active')" >> "$SUMMARY"
echo "- ssh: $(ssh -V 2>&1 || echo 'not found')" >> "$SUMMARY"

cat >> "$SUMMARY" <<'EOF'

## Flatpak Apps (count and list)
EOF
echo "- count: $(flatpak list --app 2>/dev/null | wc -l)" >> "$SUMMARY"
flatpak list --app --columns=application >> "$SUMMARY" 2>/dev/null || true

cat >> "$SUMMARY" <<'EOF'

## Gaming / Media
EOF
echo "- steam: $(steam --version 2>/dev/null || echo 'not found / not runnable')" >> "$SUMMARY"
echo "- gamescope: $(which gamescope 2>/dev/null || echo 'not found')" >> "$SUMMARY"
echo "- vlc: $(which vlc 2>/dev/null || echo 'not found')" >> "$SUMMARY"

cat >> "$SUMMARY" <<'EOF'

## Shell / Terminal / Ergonomics
EOF
echo "- shell: $SHELL" >> "$SUMMARY"
echo "- ghostty: $(which ghostty 2>/dev/null || echo 'not found')" >> "$SUMMARY"
echo "- starship: $(which starship 2>/dev/null || echo 'not found')" >> "$SUMMARY"
echo "- fzf: $(which fzf 2>/dev/null || echo 'not found')" >> "$SUMMARY"
echo "- zoxide: $(which zoxide 2>/dev/null || echo 'not found')" >> "$SUMMARY"
echo "- tmux: $(which tmux 2>/dev/null || echo 'not found')" >> "$SUMMARY"
echo "- zellij: $(which zellij 2>/dev/null || echo 'not found')" >> "$SUMMARY"
echo "- font families (first 40): $(fc-list : family 2>/dev/null | sort -u | head -n 40 | tr '\n' ',' || echo 'unknown')" >> "$SUMMARY"

cat >> "$SUMMARY" <<'EOF'

## Drift vs Old Assumptions
EOF
echo "- dnf: $(dnf --version 2>/dev/null | head -n1 || echo 'not found')" >> "$SUMMARY"
echo "- rpm package count: $(rpm -qa 2>/dev/null | wc -l)" >> "$SUMMARY"
echo "- GNOME text scaling: $(gsettings get org.gnome.desktop.interface text-scaling-factor 2>/dev/null || echo 'unknown')" >> "$SUMMARY"
