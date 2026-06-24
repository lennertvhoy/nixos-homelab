{ config, pkgs, lib, ... }:

let
  cfg = config.lennertnixos.profiles.desktop;
in
{
  config = lib.mkIf cfg.enable {
    # The desktop profile is implemented by modules/desktop/gnome.nix, which is
    # imported by the host. That module is gated by this profile option.
    # No additional packages are added here.
  };
}
