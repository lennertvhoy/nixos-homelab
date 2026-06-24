{ config, pkgs, ... }:

{
  imports = [
    ./hardware.nix
    ./disko.nix
    ../../modules/desktop/gnome.nix
    ../../modules/devtools/common.nix
    ../../modules/devtools/agents.nix
    ../../modules/containers/podman.nix
    ../../modules/remote/tailscale.nix
    ../../modules/gaming/default.nix
    ../../modules/virtualization/kvm.nix
    ../../modules/lennert-cli
    ../../modules/profiles
    ../../modules/backup
  ];

  # Shareable role profiles for the KVM demo host.
  # Profiles are composable; enable only the capabilities you need.
  # The imported capability modules above are gated by these options.
  lennertnixos.profiles = {
    base.enable = true;
    desktop.enable = true;
    developer.enable = true;
    gaming-media.enable = true;
    vm-kvm-parity.enable = true;
  };

  networking.hostName = "ff-nixos-replica-vm";
  networking.networkmanager.enable = true;

  time.timeZone = "Europe/Brussels";
  i18n.defaultLocale = "en_US.UTF-8";

  boot.loader.systemd-boot.enable = true;
  boot.loader.efi.canTouchEfiVariables = true;

  # The replica includes unfree packages such as Google Chrome and VSCode to
  # match the Fedora host. This is acceptable inside the KVM proving ground.
  nixpkgs.config.allowUnfree = true;

  users.users.ff = {
    isNormalUser = true;
    home = "/home/ff";
    description = "ff";
    extraGroups = [ "networkmanager" "wheel" "libvirtd" "kvm" ];
    initialPassword = "changeme";
  };

  home-manager = {
    useGlobalPkgs = true;
    useUserPackages = true;
    users.ff = import ../../home/ff/home.nix;
  };

  services.openssh.enable = true;

  nix.settings.experimental-features = [ "nix-command" "flakes" ];

  # Match the host's observed $EDITOR while keeping vim/nvim available.
  environment.variables.EDITOR = "nano";

  system.stateVersion = "26.05";
}
