{ config, pkgs, ... }:

{
  imports = [
    ./hardware.nix
    ./disko.nix
    ../../modules/desktop/gnome.nix
    ../../modules/devtools/common.nix
    ../../modules/virtualization/kvm.nix
  ];

  networking.hostName = "ff-nixos-replica-vm";
  networking.networkmanager.enable = true;

  time.timeZone = "Europe/Brussels";
  i18n.defaultLocale = "en_US.UTF-8";

  boot.loader.systemd-boot.enable = true;
  boot.loader.efi.canTouchEfiVariables = true;

  users.users.ff = {
    isNormalUser = true;
    home = "/home/ff";
    description = "ff";
    extraGroups = [ "networkmanager" "wheel" "libvirtd" ];
    initialPassword = "changeme";
  };

  home-manager = {
    useGlobalPkgs = true;
    useUserPackages = true;
    users.ff = import ../../home/ff/home.nix;
  };

  services.openssh.enable = true;

  nix.settings.experimental-features = [ "nix-command" "flakes" ];

  system.stateVersion = "26.05";
}
