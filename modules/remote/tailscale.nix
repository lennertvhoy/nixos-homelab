{ config, pkgs, ... }:

{
  # Tailscale daemon.  The service is enabled here but must be activated by a
  # human because authentication requires a browser/OAuth step.
  services.tailscale.enable = true;

  # Tailscale CLI for interactive setup, status checks, and ad-hoc commands.
  environment.systemPackages = with pkgs; [
    tailscale
  ];

  # Accept all traffic arriving over the tailscale0 interface.  This treats the
  # tailnet as a trusted private network without needing per-port rules here.
  networking.firewall.trustedInterfaces = [ "tailscale0" ];

  # Manual activation path:
  #
  #   1. Start/enroll the node:
  #        sudo tailscale up
  #      This prints a URL; authenticate in a browser or via OAuth.
  #
  #   2. Verify connectivity:
  #        tailscale status
  #
  #   3. (Optional) Expose Tailscale SSH so the node can be reached over SSH
  #      directly on the tailnet:
  #        sudo tailscale up --ssh
  #
  # No auth key is embedded in this module, so unattended activation is not
  # supported here.  Secrets remain in the operator's vault/browser.

  # The host configuration already enables OpenSSH on the standard port;
  # Tailscale provides the private mesh layer on top of that.
  # services.openssh.enable = true;  # already set in hosts/<hostname>/default.nix
}
