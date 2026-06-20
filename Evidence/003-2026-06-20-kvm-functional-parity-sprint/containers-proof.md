# BL-007 Containers / Podman / Docker Parity Proof

**Date:** 2026-06-20
**System:** `ff-nixos-replica-vm` (NixOS 26.05 KVM guest)
**Access:** SSH `ff@localhost:2222`

## Environment

```text
$ nixos-version
26.05.20260611.a037402 (Yarara)

$ podman --version
podman version 5.8.2

$ podman info | grep -E 'rootless|graphDriverName'
  rootlessNetworkCmd: pasta
    rootless: true
  graphDriverName: overlay
```

Rootless Podman is active and the container runtime is using the overlay
graph driver.

## Docker compatibility

```text
$ docker --version
docker version 5.8.2
```

`virtualisation.podman.dockerCompat = true` provides the `docker` CLI alias
without running a privileged Docker daemon.

## Hello-world

Both `podman run --rm hello-world` and `docker run --rm hello-world` printed
the expected "Hello from Docker!" message, confirming image pull and
rootless container execution work.

## Bind mount

```text
$ mkdir -p /tmp/podman-bind-test && echo bind-mount-ok > /tmp/podman-bind-test/file.txt
$ podman run --rm -v /tmp/podman-bind-test:/data:Z alpine cat /data/file.txt
bind-mount-ok
```

## Published port

```text
$ podman run -d --rm --name web -p 8080:80 docker.io/library/nginx:alpine
$ curl -s http://localhost:8080 | head -n 1
<!DOCTYPE html>
```

## Compose-style service

```text
$ podman-compose up -d
$ curl -s http://localhost:8081 | head -n 1
<!DOCTYPE html>
$ podman-compose down
```

`podman-compose` successfully brought up an nginx service on a second port and
cleaned it up.

## Conclusion

BL-007 container parity is **proven** inside the NixOS replica:

- Rootless Podman works.
- Docker CLI compatibility works.
- Bind mounts, published ports, and Compose-style services all work.
- No privileged Docker daemon is enabled.
