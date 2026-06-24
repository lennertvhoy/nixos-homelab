{ config, pkgs, lib, ... }:

let
  cfg = config.lennertnixos.profiles.base;
in
{
  config = lib.mkIf cfg.enable {
    # Base profile: assumptions that are safe for any shareable install.
    # This profile is enabled by default and should stay small.

    # Ensure a usable editor default without overriding an explicit user choice.
    environment.variables.EDITOR = lib.mkDefault "nano";

    # Bash completion for system packages is a baseline convenience.
    programs.bash.completion.enable = true;

    # Basic inspection tools that are useful on any system.
    environment.systemPackages = with pkgs; [
      file
      tree
      htop
      btop
      wget
      curl
    ];
  };
}
