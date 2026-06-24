{ config, pkgs, lib, ... }:

let
  cfg = config.lennertnixos.profiles.desktop;
in
{
  config = lib.mkIf cfg.enable {
    # GNOME desktop session with Wayland and GDM.
    services.xserver.enable = true;
    services.displayManager.gdm.enable = true;
    services.desktopManager.gnome.enable = true;
    services.libinput.enable = true;

    # Audio stack.
    services.pipewire = {
      enable = true;
      alsa.enable = true;
      alsa.support32Bit = true;
      pulse.enable = true;
    };

    services.pulseaudio.enable = false;
    security.rtkit.enable = true;

    # Browsers: Firefox is the NixOS default; add Chrome because it is the
    # observed primary browser on the Fedora host.
    programs.firefox.enable = true;

    # Desktop fonts.
    fonts.packages = with pkgs; [
      noto-fonts
      noto-fonts-cjk-sans
      noto-fonts-color-emoji
      jetbrains-mono
      fira-code
      source-code-pro
    ];

    # Theme and icon packages for the GNOME session.
    environment.systemPackages = with pkgs; [
      gnome-tweaks
      dconf-editor

      # Terminals: Ghostty is the observed primary terminal; gnome-console is
      # included as a safe fallback that is guaranteed to ship with GNOME.
      ghostty
      gnome-console

      # Visual themes matching the Fedora host defaults.
      papirus-icon-theme
      kdePackages.breeze
      kdePackages.breeze-icons
      kdePackages.breeze-gtk
    ];

    # GNOME usability defaults approximating the Fedora host setup.
    programs.dconf.profiles.user.databases = [{
      settings = {
        "org/gnome/desktop/interface" = {
          color-scheme = "prefer-dark";
          accent-color = "red";
          gtk-theme = "Breeze-Dark";
          icon-theme = "Papirus-Dark";
          cursor-theme = "breeze_cursors";
          font-name = "Noto Sans 11";
          document-font-name = "Noto Sans 11";
          monospace-font-name = "JetBrains Mono 11";
          clock-show-date = true;
          clock-show-seconds = true;
          clock-show-weekday = true;
          enable-hot-corners = true;
        };

        # Custom Super+Return shortcut to open Ghostty, matching the host.
        "org/gnome/settings-daemon/plugins/media-keys" = {
          custom-keybindings = [
            "/org/gnome/settings-daemon/plugins/media-keys/custom-keybindings/custom0/"
          ];
        };
        "org/gnome/settings-daemon/plugins/media-keys/custom-keybindings/custom0" = {
          name = "Ghostty";
          binding = "<Super>Return";
          command = "ghostty";
        };
      };
    }];

    services.printing.enable = false;
  };
}
