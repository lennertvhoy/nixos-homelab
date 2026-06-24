{ config, pkgs, lib, ... }:

let
  cfg = config.lennertnixos.profiles.vm-kvm-parity;
in
{
  config = lib.mkIf cfg.enable {
    # Load both KVM vendor modules; the matching one will bind to the CPU.
    # This allows the same module to work on both Intel and AMD hosts, and
    # inside a VM with CPU host-passthrough the matching vendor module will
    # load and expose /dev/kvm for nested workloads.
    boot.kernelModules = [ "kvm-intel" "kvm-amd" ];

    # libvirtd / QEMU stack.  runAsRoot keeps the VM runner simple inside the
    # replica; swtpm is enabled so TPM-emulating guests work out of the box.
    # OVMF images are shipped with QEMU by default in this nixpkgs version and
    # no longer need an explicit enable option.
    virtualisation.libvirtd = {
      enable = true;
      qemu = {
        package = pkgs.qemu_kvm;
        runAsRoot = true;
        swtpm.enable = true;
      };
    };

    # Graphical VM management and USB redirection.
    programs.virt-manager.enable = true;
    virtualisation.spiceUSBRedirection.enable = true;

    # Guest agents for when this system itself is a QEMU/KVM guest.
    services.qemuGuest.enable = true;
    services.spice-vdagentd.enable = true;

    environment.systemPackages = with pkgs; [
      # Full QEMU (provides qemu-system-x86_64 for CLI proofs and nested tests).
      qemu

      # Remote viewer for SPICE/VNC displays.
      virt-viewer
    ];
  };
}
