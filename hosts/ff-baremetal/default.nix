{ config, pkgs, ... }:

{
  # Placeholder host for the future bare-metal NixOS workstation.
  # No actionable disk layout, bootloader, or deployment plan yet.
  # See docs/adr/0002-flake-first-kvm-replica-architecture.md

  networking.hostName = "ff-baremetal";

  # Minimal boot placeholder only.
  boot.loader.grub.enable = false;

  # Placeholder filesystem so the configuration evaluates.
  fileSystems."/" = {
    device = "/dev/null";
    fsType = "ext4";
  };

  system.stateVersion = "26.05";
}
