{ config, pkgs, lib, ... }:

let
  cfg = config.lennertnixos.profile;

  profilePackages = {
    minimal = with pkgs; [
      # Minimal profile: rely on the base system only.
    ];

    daily-desktop = with pkgs; [
      # Daily desktop profile: base GNOME/apps are already in modules/desktop.
    ];

    developer = with pkgs; [
      # Extra developer tools beyond modules/devtools/common.nix.
      # Kept small to avoid bloating the VM; language servers and formatters
      # already live in the common devtools module.
      nil
      shellcheck
      tldr
    ];

    "ai-agent-workstation" = with pkgs; [
      # AI agent workstation placeholder.
      # Ollama and Python ML tooling will be added in a future slice.
    ];

    trainer = with pkgs; [
      # Trainer/classroom mode placeholder.
      # OBS, annotation tools, and demo-reset scripts will be added later.
    ];

    "homelab-admin" = with pkgs; [
      # Network, storage, and infrastructure admin tools.
      nmap
      bind # provides dig, nslookup
      mtr
      tcpdump
      iperf3
      sshfs
      rclone
      ansible
      opentofu
    ];

    "gaming-media" = with pkgs; [
      # Gaming/media placeholder.
      # Steam, Flatpak, VLC already in modules/gaming.
    ];
  };

  validProfiles = lib.attrNames profilePackages;
in
{
  config = lib.mkIf config.lennertnixos.cli.enable {
    assertions = [
      {
        assertion = lib.elem cfg validProfiles;
        message = "lennertnixos.profile must be one of: ${lib.concatStringsSep ", " validProfiles}";
      }
    ];

    environment.systemPackages = profilePackages.${cfg};
  };
}
