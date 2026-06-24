{ config, pkgs, lib, ... }:

let
  cfg = config.lennertnixos.profiles.gaming-media;
in
{
  config = lib.mkIf cfg.enable {
    # The gaming-media profile is implemented by modules/gaming/default.nix,
    # which is imported by the host. That module is gated by this profile option.

    # Additional native emulators and tools beyond the base gaming module.
    environment.systemPackages = with pkgs; [
      dolphin-emu
      retroarch
      ppsspp
      pcsx2
      bottles
    ];
  };
}
