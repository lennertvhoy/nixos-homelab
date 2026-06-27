{ config, pkgs, lib, ... }:

let
  lennert-cli-scripts = pkgs.stdenvNoCC.mkDerivation {
    pname = "lennert-cli-scripts";
    version = "0.1.0";
    src = ../../scripts/bin;
    installPhase = ''
      mkdir -p $out/bin
      cp -r $src/. $out/bin/
      chmod +x $out/bin/*
    '';
  };
in
{
  options.lennertnixos = {
    cli.enable = lib.mkOption {
      type = lib.types.bool;
      default = true;
      description = "Enable Lennert's NixOS Edition helper commands (system-about, doctor, hw-scan, migration-readiness, first-run).";
    };

    profile = lib.mkOption {
      type = lib.types.str;
      default = "daily-desktop";
      description = "Enabled role profile for this host. Used by lennert-system-about.";
    };
  };

  config = lib.mkIf config.lennertnixos.cli.enable {
    environment.systemPackages = with pkgs; [
      lennert-cli-scripts
      pciutils
      usbutils
      util-linux
      iproute2
      lshw
      python3
    ];

    environment.etc."lennertnixos/profile".text = config.lennertnixos.profile;
  };
}
