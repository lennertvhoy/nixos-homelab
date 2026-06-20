# BL-008 Tailscale / Private Remote-Access Parity Proof

**Date:** 2026-06-20
**System:** `ff-nixos-replica-vm` (NixOS 26.05 KVM guest)
**Access:** SSH `ff@localhost:2222`

## Service presence

```text
$ tailscale --version
1.98.2
  long version: 1.98.2
  go version: go1.26.3

$ systemctl status tailscaled --no-pager
● tailscaled.service - Tailscale node agent
     Loaded: loaded (/etc/systemd/system/tailscaled.service; enabled; preset: ignored)
    Drop-In: /nix/store/f5c746xw46zj8dddijvwd796hm6wknj0-system-units/tailscaled.service.d
             └─overrides.conf
     Active: active (running) since Sat 2026-06-20 21:30:30 CEST; 39s ago
     Status: "Needs login: "
```

## Authentication state

```text
$ tailscale status
Logged out.
```

The daemon is running but the node is not authenticated. This is the expected
state because no auth key is embedded in the flake.

## Manual activation path

1. Start/enroll the node:
   ```bash
   sudo tailscale up
   ```
   This prints a URL; authenticate in a browser or via OAuth.

2. Verify connectivity:
   ```bash
   tailscale status
   ```

3. Optional Tailscale SSH:
   ```bash
   sudo tailscale up --ssh
   ```

## Firewall

The module sets `networking.firewall.trustedInterfaces = [ "tailscale0" ];` so
traffic arriving over the tailnet is accepted. `services.openssh.enable = true`
remains configured at the host level.

## Conclusion

BL-008 is **partial / manual-auth-needed**. The Tailscale package, daemon, and
firewall rules are configured and running, but joining the tailnet requires a
human authentication step that cannot be automated without embedding a secret.
