{ config, pkgs, lib, ... }:

let
  cfg = config.lennertnixos.profiles.ai-workstation;
in
{
  config = lib.mkIf cfg.enable {
    # Local AI workstation profile.
    #
    # What is automated:
    # - Ollama daemon for local inference.
    # - Python with common ML/data packages.
    # - ROCm/CUDA detection helper (rocminfo / nvidia-smi equivalent where available).
    # - A small wrapper to expose GPU capability info.
    #
    # What requires manual consent / auth:
    # - Proprietary AI CLIs (Kimi Code, Claude Code, Gemini CLI, Codex CLI, etc.)
    #   are not packaged here because they require per-user authentication and are
    #   not available in nixpkgs. See docs/AI_WORKSTATION_MODE.md.
    # - GPU compute drivers on bare metal must be verified manually.

    services.ollama = {
      enable = true;
      # Listen on localhost only by default for safety.
      host = "127.0.0.1";
      port = 11434;
    };

    environment.systemPackages = with pkgs; [
      # Python ML basics. Jupyter is available but large; enable explicitly if needed.
      python3Packages.numpy
      python3Packages.pandas

      # GPU detection helpers. These print useful info even when no discrete GPU
      # is present, so they are safe in KVM.
      rocmPackages.rocminfo
      vulkan-tools
      pciutils

      # Local model storage helper script.
      (pkgs.writeShellScriptBin "lennert-ai-info" ''
        echo "=== Lennert NixOS Edition — AI workstation info ==="
        echo ""
        echo "Ollama service: $(${pkgs.systemd}/bin/systemctl is-active ollama 2>/dev/null || echo inactive)"
        echo "Ollama endpoint: http://127.0.0.1:11434"
        echo ""
        echo "GPU detection:"
        ${pkgs.pciutils}/bin/lspci -nn | ${pkgs.gnugrep}/bin/grep -Ei 'vga|3d|display' || echo "No display/GPU adapter reported by lspci."
        echo ""
        echo "ROCm info:"
        ${pkgs.rocmPackages.rocminfo}/bin/rocminfo 2>/dev/null | ${pkgs.gnugrep}/bin/grep -E 'Name:|Marketing Name' | ${pkgs.coreutils}/bin/head -n 10 || echo "rocminfo did not report a device (expected in most VMs)."
        echo ""
        echo "Vulkan info (first device):"
        ${pkgs.vulkan-tools}/bin/vulkaninfo --summary 2>/dev/null | ${pkgs.gnugrep}/bin/grep -E 'deviceName|deviceType' | ${pkgs.coreutils}/bin/head -n 6 || echo "vulkaninfo did not report a device (expected in most VMs)."
        echo ""
        echo "Proprietary AI CLIs require manual install/auth. See docs/AI_WORKSTATION_MODE.md."
      '')
    ];
  };
}
