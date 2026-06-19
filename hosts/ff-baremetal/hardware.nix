{ config, lib, pkgs, modulesPath, ... }:

{
  imports = [ ];

  # Placeholder hardware configuration.
  # Real hardware facts must be captured before this host is activated.

  boot.initrd.availableKernelModules = [ ];
  boot.kernelModules = [ ];
  boot.extraModulePackages = [ ];

  fileSystems."/" = lib.mkDefault {
    device = "/dev/disk/by-label/nixos";
    fsType = "ext4";
  };

  nixpkgs.hostPlatform = lib.mkDefault "x86_64-linux";
}
