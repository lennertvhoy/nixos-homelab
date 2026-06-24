{ config, pkgs, lib, ... }:

let
  cfg = config.lennertnixos.profiles.gaming-media;
in
{
  config = lib.mkIf cfg.enable {
    # Enable Steam, its 32-bit runtime libraries, and game-controller udev rules.
    programs.steam.enable = true;

    # Enable Flatpak for sandboxed apps such as Heroic, Lutris, or Moonlight.
    services.flatpak.enable = true;

    # Media and graphics diagnostic tools available to all users.
    environment.systemPackages = with pkgs; [
      vlc
      mesa-demos # provides glxinfo
      vulkan-tools # provides vulkaninfo
      libva-utils # provides vainfo
    ];

    # KVM limitation notes:
    # - AMD GPU performance and Proton performance cannot be meaningfully
    #   validated inside a generic KVM VM without GPU passthrough.
    # - Sunshine / Moonlight Wayland streaming behavior is not validated here.
    # - Game controller USB / Bluetooth passthrough is not validated here.
    # - Steam runtime / package presence is the realistic proof target for this
    #   slice.
    #
    # If declarative Flatpak remote setup is not clean, add the default remote
    # manually with:
    #   flatpak remote-add --if-not-exists flathub https://flathub.org/repo/flathub.flatpakrepo
  };
}
