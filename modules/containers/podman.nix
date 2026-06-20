{ config, pkgs, ... }:

{
  # Rootless-by-default Podman with Docker CLI compatibility.
  # No privileged Docker daemon is enabled; podman emulates the docker CLI
  # via dockerCompat and provides a drop-in docker binary alias.
  virtualisation.containers.enable = true;
  virtualisation.podman = {
    enable = true;
    dockerCompat = true;
    defaultNetwork.settings.dns_enabled = true;
  };

  environment.systemPackages = with pkgs; [
    podman-compose
    buildah
    skopeo
  ];
}
