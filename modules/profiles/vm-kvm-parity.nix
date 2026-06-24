{ config, pkgs, lib, ... }:

let
  cfg = config.lennertnixos.profiles.vm-kvm-parity;
in
{
  config = lib.mkIf cfg.enable {
    # The VM/KVM parity profile is implemented by modules/virtualization/kvm.nix,
    # which is imported by the host. That module is gated by this profile option.
    # No additional packages are added here.
  };
}
