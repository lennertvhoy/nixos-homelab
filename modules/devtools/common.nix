{ config, pkgs, lib, ... }:

let
  cfg = config.lennertnixos.profiles.developer;
in
{
  config = lib.mkIf cfg.enable {
    # Core development tools available to all users.
    environment.systemPackages = with pkgs; [
      # Version control
      git
      git-lfs

      # Editors
      vim
      neovim
      nano

      # Modern CLI conveniences
      ripgrep
      fd
      fzf
      tree
      htop
      btop
      wget
      curl
      jq
      yq-go
      bat
      eza
      zoxide
      delta
      lazygit
      zellij
      tmux

      # Archives and inspection
      unzip
      p7zip
      file

      # Network / hardware inspection
      bind
      pciutils
      usbutils

      # Build tooling
      gnumake
      cmake
      gcc

      # Nix workflow helpers
      nixd
      alejandra
      nixpkgs-fmt
    ];

    # Bash completion for system packages.
    programs.bash.completion.enable = true;
  };
}
