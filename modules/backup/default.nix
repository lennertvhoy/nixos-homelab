{ config, pkgs, lib, ... }:

{
  options.lennertnixos.backup.enable = lib.mkOption {
    type = lib.types.bool;
    default = true;
    description = "Install the backup tooling foundation (restic) and helper scripts.";
  };

  config = lib.mkIf config.lennertnixos.backup.enable {
    environment.systemPackages = with pkgs; [
      restic
    ];

    # A small marker file so helper scripts can detect that the backup module
    # is enabled without parsing the Nix expression.
    environment.etc."lennertnixos/backup-enabled".text = "restic";
  };
}
