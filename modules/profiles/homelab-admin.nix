{ config, pkgs, lib, ... }:

let
  cfg = config.lennertnixos.profiles.homelab-admin;
in
{
  config = lib.mkIf cfg.enable {
    # Homelab admin profile.
    #
    # Network, storage, and infrastructure admin tools. This profile is
    # intentionally conservative: it avoids large closed-source tools and keeps
    # the VM image reasonable.

    environment.systemPackages = with pkgs; [
      # Network diagnostics
      nmap
      bind # dig, nslookup
      mtr
      tcpdump
      iperf3
      iproute2
      inetutils

      # Remote / sync
      sshfs
      rclone
      rsync

      # Infrastructure as code
      ansible
      opentofu

      # Kubernetes tooling (optional but common); kept small with kubectl only.
      kubectl

      # Backup candidates for future comparison.
      restic
      kopia
    ];
  };
}
