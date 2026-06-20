# Homelab Admin Mode

The `homelab-admin` profile adds a bounded set of network, storage, and infrastructure tools for managing a home lab. It is designed around a Tailscale-first access model.

## Enabled packages

When `lennertnixos.profile = "homelab-admin";` is set, the following packages are added:

- `nmap` — network discovery and security scanning
- `bind` — DNS tools (`dig`, `nslookup`)
- `mtr` — combined traceroute and ping
- `tcpdump` — packet capture
- `iperf3` — bandwidth testing
- `sshfs` — mount remote filesystems over SSH
- `rclone` — sync with cloud and SFTP endpoints
- `ansible` — configuration management
- `opentofu` — infrastructure as code (open-source Terraform fork)

## Tailscale-first admin docs

Access your homelab devices over Tailscale when possible:

```bash
sudo tailscale up
ssh user@hostname.tailnet-name.ts.net
```

This avoids exposing SSH to the public internet.

## Common workflows

### Discover devices on the local network

```bash
nmap -sn 192.168.1.0/24
```

### DNS lookup

```bash
dig @192.168.1.1 example.home.arpa
```

### Packet capture on an interface

```bash
sudo tcpdump -i eth0 -n host 192.168.1.10
```

### Mount a remote directory

```bash
sshfs user@server:/path /mnt/remote
```

### Sync a backup to cloud storage

```bash
rclone sync /home/ff/Documents remote:backups/documents
```

## Optional future tools

- `kubectl` and `helm` for Kubernetes clusters
- `opentofu` modules for cloud VMs
- `restic` or `kopia` for backup orchestration
- `wireshark` or `tshark` for GUI/CLI packet analysis

## Status

- `homelab-admin` profile is implemented with a conservative package set.
- Tailscale, SSH, and rclone workflows require manual authentication.
- Kubernetes tools are not installed by default to avoid bloat.
