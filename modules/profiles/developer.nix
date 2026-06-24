{ config, pkgs, lib, ... }:

let
  cfg = config.lennertnixos.profiles.developer;
in
{
  config = lib.mkIf cfg.enable {
    # The developer profile is implemented by modules/devtools/common.nix and
    # modules/devtools/agents.nix, which are imported by the host. Those modules
    # are gated by this profile option.

    # Extra developer tooling beyond the common devtools and agent runtimes.
    environment.systemPackages = with pkgs; [
      nil
      shellcheck
      tldr
    ];
  };
}
