{ config, pkgs, lib, ... }:

{
  imports = [
    ./base.nix
    ./desktop.nix
    ./developer.nix
    ./ai-workstation.nix
    ./trainer.nix
    ./homelab-admin.nix
    ./gaming-media.nix
    ./vm-kvm-parity.nix
  ];

  options.lennertnixos = {
    profiles = {
      base.enable = lib.mkEnableOption "the common base profile (recommended for all installs)" // {
        default = true;
      };
      desktop.enable = lib.mkEnableOption "the daily-desktop profile (GNOME, browsers, fonts, themes)";
      developer.enable = lib.mkEnableOption "the developer profile (extra language tooling and diagnostics)";
      ai-workstation.enable = lib.mkEnableOption "the local AI workstation profile (Ollama, Python ML basics, ROCm/CUDA detection)";
      trainer.enable = lib.mkEnableOption "the trainer/classroom profile (OBS, annotation, demo tools)";
      homelab-admin.enable = lib.mkEnableOption "the homelab-admin profile (network, storage, and infrastructure tools)";
      gaming-media.enable = lib.mkEnableOption "the gaming/media profile (Steam, Flatpak, GPU diagnostics, media players)";
      vm-kvm-parity.enable = lib.mkEnableOption "the VM/KVM parity profile (libvirt, QEMU, virt-manager)";
    };
  };
}
