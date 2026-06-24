#!/usr/bin/env bash
# Cross-platform bootstrap for Lennert's NixOS Edition contributors.
#
# Goals:
#   - Detect the host platform.
#   - Explain what would be installed/configured.
#   - Require explicit confirmation before installing anything.
#   - Prefer Nix / nix develop where available.
#   - Make manual prerequisites explicit when automatic setup is unsafe.
#
# Usage:
#   ./scripts/bootstrap.sh --help       Show help.
#   ./scripts/bootstrap.sh --dry-run    Print the plan without touching the system.
#   ./scripts/bootstrap.sh              Print the plan and ask before acting.

set -euo pipefail

REPO_ROOT="$(cd "$(dirname "$0")/.." && pwd)"
DRY_RUN=false
CONFIRMED=false

log() {
  echo "[bootstrap] $*"
}

warn() {
  echo "[bootstrap] WARNING: $*" >&2
}

error() {
  echo "[bootstrap] ERROR: $*" >&2
  exit 1
}

detect_platform() {
  if [[ -f /etc/os-release ]]; then
    # shellcheck source=/dev/null
    . /etc/os-release
    case "$ID" in
      fedora) echo "fedora" ;;
      ubuntu|debian) echo "debian" ;;
      nixos) echo "nixos" ;;
      *) echo "linux-other" ;;
    esac
  elif [[ "$(uname -s)" == "Darwin" ]]; then
    echo "macos"
  else
    echo "unknown"
  fi
}

have_command() {
  command -v "$1" >/dev/null 2>&1
}

print_help() {
  cat <<'EOF'
Lennert's NixOS Edition — contributor bootstrap

This script checks that the tools needed to build/evaluate the flake are
available on your host, and offers to install missing ones. It never installs
anything without your explicit confirmation.

Usage:
  ./scripts/bootstrap.sh --help       Show this help.
  ./scripts/bootstrap.sh --dry-run    Print the plan without changing anything.
  ./scripts/bootstrap.sh              Print the plan and ask to proceed.

Supported platforms:
  - Fedora (dnf)
  - Ubuntu / Debian (apt)
  - NixOS (validation only; use the system flake on NixOS)
  - macOS (manual prerequisites explained)

What the script checks for:
  - Nix with flake support
  - git
  - python3
  - make
  - qemu / kvm-related groups (Fedora only; explained, not auto-installed)

After dependencies are present, it runs:
  python3 scripts/check_state_docs.py --bootstrap-gate

For the full VM build:
  make build-vm

For a lighter evaluation:
  nix flake check
  nix run nixpkgs#nixos-rebuild -- build-vm --flake .#ff-nixos-replica-vm
EOF
}

print_plan() {
  local platform="$1"
  local missing=()

  echo ""
  echo "=== Bootstrap plan ==="
  echo "Platform: $platform"
  echo "Repository: $REPO_ROOT"
  echo ""

  case "$platform" in
    fedora)
      echo "On Fedora this script can install missing packages with 'sudo dnf install' if you confirm."
      ;;
    debian)
      echo "On Ubuntu/Debian this script can install missing packages with 'sudo apt install' if you confirm."
      ;;
    nixos)
      echo "On NixOS this script only validates the flake; use the NixOS system configuration to install tools."
      ;;
    macos)
      echo "On macOS automatic installation is not supported. The script will explain manual steps."
      ;;
    *)
      echo "Automatic installation is not supported on this platform. The script will explain manual steps."
      ;;
  esac

  echo ""
  echo "Checking for required tools:"

  if have_command nix; then
    echo "  [ok] nix: $(nix --version)"
    if nix flake --help >/dev/null 2>&1; then
      echo "  [ok] nix flake support detected"
    else
      echo "  [missing] nix flake support (enable experimental features: nix-command flakes)"
      missing+=("nix experimental features")
    fi
  else
    echo "  [missing] nix package manager"
    missing+=("nix")
  fi

  if have_command git; then
    echo "  [ok] git: $(git --version)"
  else
    echo "  [missing] git"
    missing+=("git")
  fi

  if have_command python3; then
    echo "  [ok] python3: $(python3 --version)"
  else
    echo "  [missing] python3"
    missing+=("python3")
  fi

  if have_command make; then
    echo "  [ok] make: $(make --version | head -n1)"
  else
    echo "  [missing] make"
    missing+=("make")
  fi

  if [[ ${#missing[@]} -eq 0 ]]; then
    echo ""
    echo "All required tools are present. No packages need to be installed."
  else
    echo ""
    echo "Missing items:"
    for item in "${missing[@]}"; do
      echo "  - $item"
    done
  fi

  echo ""
  echo "Next steps after bootstrap:"
  echo "  python3 scripts/check_state_docs.py --bootstrap-gate"
  echo "  nix flake check"
  echo "  make build-vm      (or make test-fast for a lighter smoke test)"
}

install_fedora() {
  local missing=()
  have_command nix || missing+=(nix)
  have_command git || missing+=(git)
  have_command python3 || missing+=(python3)
  have_command make || missing+=(make)

  if [[ ${#missing[@]} -eq 0 ]]; then
    log "All required tools already present."
    return 0
  fi

  local pkgs=()
  for item in "${missing[@]}"; do
    case "$item" in
      nix) warn "Nix must be installed via the official installer. Run:"; warn "  curl -L https://nixos.org/nix/install | sh"; return 1 ;;
      git) pkgs+=(git) ;;
      python3) pkgs+=(python3) ;;
      make) pkgs+=(make) ;;
    esac
  done

  if [[ ${#pkgs[@]} -gt 0 ]]; then
    log "Would install with: sudo dnf install -y ${pkgs[*]}"
    if [[ "$DRY_RUN" == true ]]; then
      return 0
    fi
    if [[ "$CONFIRMED" != true ]]; then
      read -rp "Proceed with dnf install? [y/N] " answer
      [[ "$answer" =~ ^[Yy]$ ]] || { log "Aborted by user."; return 1; }
    fi
    sudo dnf install -y "${pkgs[@]}"
  fi

  log "Fedora bootstrap complete."
  log "Note: KVM/libvirt membership is not changed automatically. To run VMs you may need:"
  log "  sudo usermod -aG libvirt,kvm \$USER"
  log "  (then log out and back in)"
}

install_debian() {
  local missing=()
  have_command nix || missing+=(nix)
  have_command git || missing+=(git)
  have_command python3 || missing+=(python3)
  have_command make || missing+=(make)

  if [[ ${#missing[@]} -eq 0 ]]; then
    log "All required tools already present."
    return 0
  fi

  local pkgs=()
  for item in "${missing[@]}"; do
    case "$item" in
      nix) warn "Nix must be installed via the official installer. Run:"; warn "  curl -L https://nixos.org/nix/install | sh"; return 1 ;;
      git) pkgs+=(git) ;;
      python3) pkgs+=(python3) ;;
      make) pkgs+=(build-essential) ;;
    esac
  done

  if [[ ${#pkgs[@]} -gt 0 ]]; then
    log "Would install with: sudo apt update && sudo apt install -y ${pkgs[*]}"
    if [[ "$DRY_RUN" == true ]]; then
      return 0
    fi
    if [[ "$CONFIRMED" != true ]]; then
      read -rp "Proceed with apt install? [y/N] " answer
      [[ "$answer" =~ ^[Yy]$ ]] || { log "Aborted by user."; return 1; }
    fi
    sudo apt update
    sudo apt install -y "${pkgs[@]}"
  fi

  log "Debian/Ubuntu bootstrap complete."
}

install_nixos() {
  log "NixOS detected. No host packages are installed by this script."
  log "If a tool is missing, add it to the NixOS configuration and rebuild."
}

install_macos() {
  log "macOS detected. Automatic installation is not supported."
  log "Manual prerequisites:"
  log "  1. Install the Nix package manager: https://nixos.org/download.html"
  log "  2. Install git (ships with Xcode Command Line Tools or via nixpkgs)."
  log "  3. This flake targets x86_64-linux NixOS; macOS can only run evaluation"
  log "     and linting, not the VM build."
}

install_other() {
  log "Unsupported platform for automatic installation."
  log "Manual prerequisites:"
  log "  1. Install the Nix package manager with flake support."
  log "  2. Install git, python3, and make."
  log "  3. Run: python3 scripts/check_state_docs.py --bootstrap-gate"
}

run_validation() {
  log "Running state documentation hygiene check..."
  (cd "$REPO_ROOT" && python3 scripts/check_state_docs.py --bootstrap-gate)
  log "Hygiene check passed."
}

main() {
  for arg in "$@"; do
    case "$arg" in
      --help|-h)
        print_help
        exit 0
        ;;
      --dry-run|-n)
        DRY_RUN=true
        ;;
      --yes|-y)
        CONFIRMED=true
        ;;
      *)
        error "Unknown argument: $arg. Use --help for usage."
        ;;
    esac
  done

  local platform
  platform="$(detect_platform)"

  print_plan "$platform"

  if [[ "$DRY_RUN" == true ]]; then
    log "Dry-run mode: no changes made."
    exit 0
  fi

  case "$platform" in
    fedora) install_fedora ;;
    debian) install_debian ;;
    nixos) install_nixos ;;
    macos) install_macos ;;
    *) install_other ;;
  esac

  run_validation
}

main "$@"
