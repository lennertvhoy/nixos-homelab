{ config, pkgs, lib, ... }:

let
  cfg = config.lennertnixos.profiles.trainer;
in
{
  config = lib.mkIf cfg.enable {
    # Trainer / classroom profile.
    #
    # What is automated:
    # - OBS Studio for screen recording / streaming demos.
    # - Terminal readability tools (zoom helpers, large-font launcher).
    # - Annotation tool (gromit-mux / gromit-mpx equivalent if available).
    # - Basic network demo tools.
    #
    # What requires manual setup:
    # - Demo reset scripts that wipe user data must be reviewed before use.
    # - Student-safe sandboxing is environment-specific.

    environment.systemPackages = with pkgs; [
      # Screen recording and streaming.
      obs-studio

      # Annotation / on-screen drawing.
      gromit-mpx

      # Terminal readability helpers.
      # Ghostty supports font zoom via keybindings; add a wrapper for a
      # presentation-sized terminal.
      (pkgs.writeShellScriptBin "ghostty-big" ''
        exec ${pkgs.ghostty}/bin/ghostty --font-size=18 --window-decoration=false "$@"
      '')

      # Network / demo utilities.
      iproute2
      inetutils
      nmap

      # Markdown note taking.
      pandoc
    ];
  };
}
