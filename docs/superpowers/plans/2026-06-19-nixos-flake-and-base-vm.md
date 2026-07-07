# NixOS Flake Skeleton and Base Bootable KVM VM Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use `superpowers:subagent-driven-development` (recommended) or `superpowers:executing-plans` to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Create a flake-first NixOS 26.05 configuration and build a base bootable KVM VM (`ff-nixos-replica-vm`) with GNOME, user `ff`, Home Manager, and dev tools.

**Architecture:** A `flake.nix` entrypoint pins nixpkgs 26.05, home-manager, and disko. Host-specific configs live under `hosts/ff-nixos-replica-vm/`. Reusable modules live under `modules/`. The VM is built with `nixos-rebuild build-vm` against the flake.

**Tech Stack:** Nix, NixOS 26.05, Home Manager (NixOS module), disko, KVM/libvirt.

---

## File Structure

```text
nixos-homelab/
  flake.nix
  flake.lock
  hosts/
    ff-nixos-replica-vm/
      default.nix
      hardware.nix
      disko.nix
    ff-baremetal/
      default.nix
      hardware.nix
      disko.nix
  modules/
    desktop/
      gnome.nix
    devtools/
      common.nix
    virtualization/
      kvm.nix
    gaming/
      steam.nix
    containers/
      podman.nix
    networking/
      tailscale.nix
    remote-access/
      rdp.nix
    state-dd/
      default.nix
  home/
    ff/
      home.nix
  secrets/
    README.md
```

---

### Task 1: Verify Nix tooling and approve installation if absent

**Files:**
- Read: `PROJECT_STATE.yaml` (nix_tooling section)
- Modify: `WORKLOG.md` if installation is approved

- [ ] **Step 1: Check whether Nix is installed**

Run:

```bash
nix --version
```

Expected: version output such as `nix (Nix) 2.26.x` or command not found.

- [ ] **Step 2: If Nix is missing, ask the user for explicit approval to install**

Do not install silently. Use `AskUserQuestion` with options:

- "Approve official Nix installer (single-user)"
- "Approve Determinate Nix installer"
- "Defer installation; mark BL-003 validation as pending"

Record the outcome in `WORKLOG.md`.

- [ ] **Step 3: Verify Nix works after any installation**

Run:

```bash
nix --version
```

Expected: version output.

- [ ] **Step 4: Enable flakes if using official Nix installer**

Run:

```bash
mkdir -p ~/.config/nix && echo "experimental-features = nix-command flakes" >> ~/.config/nix/nix.conf
```

Expected: `~/.config/nix/nix.conf` contains the experimental-features line.

---

### Task 2: Create flake.nix

**Files:**
- Create: `flake.nix`

- [ ] **Step 1: Write flake.nix**

```nix
{
  description = "Shareable NixOS homelab flake for a Fedora-workstation replica";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-26.05";

    home-manager = {
      url = "github:nix-community/home-manager/release-26.05";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    disko = {
      url = "github:nix-community/disko";
      inputs.nixpkgs.follows = "nixpkgs";
    };
  };

  outputs = { self, nixpkgs, home-manager, disko, ... }@inputs:
    let
      system = "x86_64-linux";
    in
    {
      nixosConfigurations = {
        ff-nixos-replica-vm = nixpkgs.lib.nixosSystem {
          inherit system;
          specialArgs = { inherit inputs; };
          modules = [
            disko.nixosModules.disko
            home-manager.nixosModules.home-manager
            ./hosts/ff-nixos-replica-vm
          ];
        };

        ff-baremetal = nixpkgs.lib.nixosSystem {
          inherit system;
          specialArgs = { inherit inputs; };
          modules = [
            ./hosts/ff-baremetal
          ];
        };
      };
    };
}
```

- [ ] **Step 2: Lock inputs**

Run:

```bash
nix flake lock
```

Expected: `flake.lock` is created.

- [ ] **Step 3: Run initial flake check**

Run:

```bash
nix flake check
```

Expected: FAIL because referenced host directories do not exist yet.

- [ ] **Step 4: Commit**

```bash
git add flake.nix flake.lock
git commit -m "feat(flake): add flake.nix pinned to nixos-26.05"
```

---

### Task 3: Create directory structure and placeholder modules

**Files:**
- Create: `hosts/ff-baremetal/default.nix`
- Create: `hosts/ff-baremetal/hardware.nix`
- Create: `hosts/ff-baremetal/disko.nix`
- Create: `modules/gaming/steam.nix`
- Create: `modules/containers/podman.nix`
- Create: `modules/networking/tailscale.nix`
- Create: `modules/remote-access/rdp.nix`
- Create: `modules/state-dd/default.nix`
- Create: `secrets/README.md`

- [ ] **Step 1: Create placeholder host ff-baremetal/default.nix**

```nix
{ config, pkgs, ... }:

{
  # Placeholder host for the future bare-metal NixOS workstation.
  # No actionable disk layout, bootloader, or deployment plan yet.
  # See docs/adr/0002-flake-first-kvm-replica-architecture.md

  networking.hostName = "ff-baremetal";

  # Minimal boot placeholder only.
  boot.loader.grub.enable = false;

  system.stateVersion = "26.05";
}
```

- [ ] **Step 2: Create placeholder host ff-baremetal/hardware.nix**

```nix
{ config, lib, pkgs, modulesPath, ... }:

{
  imports = [ ];

  # Placeholder hardware configuration.
  # Real hardware facts must be captured before this host is activated.

  boot.initrd.availableKernelModules = [ ];
  boot.kernelModules = [ ];
  boot.extraModulePackages = [ ];

  fileSystems."/" = lib.mkDefault {
    device = "/dev/disk/by-label/nixos";
    fsType = "ext4";
  };

  nixpkgs.hostPlatform = lib.mkDefault "x86_64-linux";
}
```

- [ ] **Step 3: Create placeholder host ff-baremetal/disko.nix**

```nix
{
  # Placeholder disko layout for the future bare-metal host.
  # Do not activate until bare-metal migration is approved.
}
```

- [ ] **Step 4: Create placeholder modules**

`modules/gaming/steam.nix`:

```nix
{ config, pkgs, ... }:

{
  # Placeholder for Steam / Proton / Gamescope parity.
  # Not enabled in the base VM milestone (BL-004).
}
```

`modules/containers/podman.nix`:

```nix
{ config, pkgs, ... }:

{
  # Placeholder for Podman / Docker parity.
  # Not enabled in the base VM milestone (BL-004).
}
```

`modules/networking/tailscale.nix`:

```nix
{ config, pkgs, ... }:

{
  # Placeholder for Tailscale mesh VPN parity.
  # Not enabled in the base VM milestone (BL-004).
}
```

`modules/remote-access/rdp.nix`:

```nix
{ config, pkgs, ... }:

{
  # Placeholder for RDP / SSH / remote access parity.
  # Not enabled in the base VM milestone (BL-004).
}
```

`modules/state-dd/default.nix`:

```nix
{ config, pkgs, ... }:

{
  # Placeholder for StateDD workflow helpers.
}
```

- [ ] **Step 5: Create secrets README**

`secrets/README.md`:

```markdown
# Secrets

This directory will hold sops-nix encrypted secrets.

No secrets are stored yet. See the architecture design doc before adding any.
```

- [ ] **Step 6: Commit**

```bash
git add hosts/ff-baremetal modules secrets
git commit -m "chore(scaffold): add placeholder hosts and modules"
```

---

### Task 4: Create devtools module

**Files:**
- Create: `modules/devtools/common.nix`

- [ ] **Step 1: Write modules/devtools/common.nix**

```nix
{ config, pkgs, ... }:

{
  environment.systemPackages = with pkgs; [
    git
    vim
    ripgrep
    fd
    fzf
    tree
    htop
    wget
    curl
  ];

  programs.bash.completion.enable = true;
}
```

- [ ] **Step 2: Commit**

```bash
git add modules/devtools/common.nix
git commit -m "feat(modules): add devtools/common module"
```

---

### Task 5: Create desktop/gnome module

**Files:**
- Create: `modules/desktop/gnome.nix`

- [ ] **Step 1: Write modules/desktop/gnome.nix**

```nix
{ config, pkgs, ... }:

{
  services.xserver = {
    enable = true;
    displayManager.gdm.enable = true;
    desktopManager.gnome.enable = true;
    libinput.enable = true;
  };

  services.pipewire = {
    enable = true;
    alsa.enable = true;
    alsa.support32Bit = true;
    pulse.enable = true;
  };

  hardware.pulseaudio.enable = false;
  security.rtkit.enable = true;

  programs.firefox.enable = true;

  environment.systemPackages = with pkgs; [
    gnome-tweaks
  ];

  services.printing.enable = false;
}
```

- [ ] **Step 2: Commit**

```bash
git add modules/desktop/gnome.nix
git commit -m "feat(modules): add GNOME desktop module"
```

---

### Task 6: Create virtualization/kvm module

**Files:**
- Create: `modules/virtualization/kvm.nix`

- [ ] **Step 1: Write modules/virtualization/kvm.nix**

```nix
{ config, pkgs, ... }:

{
  boot.kernelModules = [ "kvm-intel" "kvm-amd" ];

  virtualisation.libvirtd = {
    enable = true;
    qemu = {
      package = pkgs.qemu_kvm;
      runAsRoot = true;
    };
  };

  services.qemuGuest.enable = true;
  services.spice-vdagentd.enable = true;

  environment.systemPackages = with pkgs; [
    virt-manager
    virt-viewer
  ];
}
```

- [ ] **Step 2: Commit**

```bash
git add modules/virtualization/kvm.nix
git commit -m "feat(modules): add virtualization/kvm module"
```

---

### Task 7: Create Home Manager config

**Files:**
- Create: `home/ff/home.nix`

- [ ] **Step 1: Write home/ff/home.nix**

```nix
{ config, pkgs, ... }:

{
  home.username = "ff";
  home.homeDirectory = "/home/ff";

  programs.home-manager.enable = true;

  programs.bash = {
    enable = true;
    shellAliases = {
      ll = "ls -la";
    };
  };

  programs.git = {
    enable = true;
    userName = "ff";
    userEmail = "ff@localhost";
  };

  home.packages = with pkgs; [
    ripgrep
    fd
    fzf
  ];

  home.stateVersion = "26.05";
}
```

- [ ] **Step 2: Commit**

```bash
git add home/ff/home.nix
git commit -m "feat(home): add ff home-manager config"
```

---

### Task 8: Create ff-nixos-replica-vm host config

**Files:**
- Create: `hosts/ff-nixos-replica-vm/default.nix`
- Create: `hosts/ff-nixos-replica-vm/hardware.nix`
- Create: `hosts/ff-nixos-replica-vm/disko.nix`

- [ ] **Step 1: Write hosts/ff-nixos-replica-vm/default.nix**

```nix
{ config, pkgs, ... }:

{
  imports = [
    ./hardware.nix
    ./disko.nix
    ../../modules/desktop/gnome.nix
    ../../modules/devtools/common.nix
    ../../modules/virtualization/kvm.nix
  ];

  networking.hostName = "ff-nixos-replica-vm";
  networking.networkmanager.enable = true;

  time.timeZone = "Europe/Brussels";
  i18n.defaultLocale = "en_US.UTF-8";

  boot.loader.systemd-boot.enable = true;
  boot.loader.efi.canTouchEfiVariables = true;

  users.users.ff = {
    isNormalUser = true;
    home = "/home/ff";
    description = "ff";
    extraGroups = [ "networkmanager" "wheel" "libvirtd" ];
    initialPassword = "changeme";
  };

  home-manager = {
    useGlobalPkgs = true;
    useUserPackages = true;
    users.ff = import ../../home/ff/home.nix;
  };

  services.openssh.enable = true;

  nix.settings.experimental-features = [ "nix-command" "flakes" ];

  system.stateVersion = "26.05";
}
```

- [ ] **Step 2: Write hosts/ff-nixos-replica-vm/hardware.nix**

```nix
{ config, lib, pkgs, modulesPath, ... }:

{
  imports = [ ];

  boot.initrd.availableKernelModules = [ "xhci_pci" "virtio_pci" "usb_storage" "sd_mod" "sr_mod" ];
  boot.initrd.kernelModules = [ "virtio_gpu" ];
  boot.kernelModules = [ "kvm-intel" "kvm-amd" ];
  boot.extraModulePackages = [ ];

  swapDevices = [ ];

  nixpkgs.hostPlatform = lib.mkDefault "x86_64-linux";
  hardware.cpu.intel.updateMicrocode = lib.mkDefault config.hardware.enableRedistributableFirmware;
  hardware.cpu.amd.updateMicrocode = lib.mkDefault config.hardware.enableRedistributableFirmware;
}
```

- [ ] **Step 3: Write hosts/ff-nixos-replica-vm/disko.nix**

```nix
{
  disko.devices = {
    disk = {
      main = {
        type = "disk";
        device = "/dev/vda";
        content = {
          type = "gpt";
          partitions = {
            boot = {
              size = "512M";
              type = "EF00";
              content = {
                type = "filesystem";
                format = "vfat";
                mountpoint = "/boot";
                mountOptions = [ "umask=0077" ];
              };
            };
            root = {
              size = "100%";
              content = {
                type = "filesystem";
                format = "ext4";
                mountpoint = "/";
              };
            };
          };
        };
      };
    };
  };
}
```

- [ ] **Step 4: Run flake check**

Run:

```bash
nix flake check
```

Expected: PASS or errors that must be fixed before proceeding.

- [ ] **Step 5: Commit**

```bash
git add hosts/ff-nixos-replica-vm
git commit -m "feat(hosts): add ff-nixos-replica-vm config with disko"
```

---

### Task 9: Build the base bootable VM

**Files:**
- Test: flake output evaluation

- [ ] **Step 1: Build the VM image**

Run:

```bash
nixos-rebuild build-vm --flake .#ff-nixos-replica-vm
```

Expected: A VM script is produced, typically at `./result/bin/run-*-vm`.

- [ ] **Step 2: Verify the VM script exists**

Run:

```bash
ls -la ./result/bin/
```

Expected: A `run-ff-nixos-replica-vm-vm` or similar executable.

- [ ] **Step 3: Run the VM**

Run:

```bash
./result/bin/run-*-vm
```

Expected: A QEMU window appears and begins booting NixOS.

- [ ] **Step 4: Handle disko conflicts if build-vm fails**

If `build-vm` fails because disko conflicts with the VM image builder, temporarily disable `disko.nix` import in `hosts/ff-nixos-replica-vm/default.nix`, rerun `build-vm`, and document the limitation in `WORKLOG.md`. Re-enable disko in a follow-up slice.

---

### Task 10: Capture evidence of booted VM

**Files:**
- Create: `Evidence/2026-06-19-nixos-base-vm-boot/`
- Modify: `docs/EVIDENCE_LOG.md`
- Modify: `WORKLOG.md`

- [ ] **Step 1: Wait for GNOME desktop and take a screenshot**

Use the desktop screenshot tool to capture the VM showing the GNOME desktop.
Save to:

```text
Evidence/2026-06-19-nixos-base-vm-boot/gnome-desktop.png
```

- [ ] **Step 2: Add evidence log entry**

Append to `docs/EVIDENCE_LOG.md`:

```yaml
- ID: EV-2026-06-19-002
  File: Evidence/2026-06-19-nixos-base-vm-boot/gnome-desktop.png
  Title: Base NixOS 26.05 KVM VM booted to GNOME desktop
  Source/System: screenshot
  Action: Built ff-nixos-replica-vm with nixos-rebuild build-vm and started it in QEMU
  Shows:
    - NixOS 26.05 VM boots successfully
    - GNOME desktop is visible and usable
    - User ff can log in
  Proves:
    - The flake skeleton produces a bootable NixOS system
    - BL-004 base bootable VM milestone is achieved
  Type: integration
  as_of: 2026-06-19T00:00:00+02:00
  Notes: |
    Replace the timestamp with the actual capture time.
```

- [ ] **Step 3: Update WORKLOG.md**

Append a dated entry summarizing the BL-004 completion, verification, and evidence.

- [ ] **Step 4: Commit evidence and log updates**

```bash
git add Evidence docs/EVIDENCE_LOG.md WORKLOG.md
git commit -m "docs(evidence): add BL-004 base VM boot evidence"
```

---

### Task 11: Run hygiene checks and final handoff

**Files:**
- Read: `scripts/check_state_docs.py`

- [ ] **Step 1: Run state documentation hygiene check**

Run:

```bash
python3 scripts/check_state_docs.py
```

Expected: All checks passed.

- [ ] **Step 2: Run bootstrap gate check**

Run:

```bash
python3 scripts/check_state_docs.py --bootstrap-gate
```

Expected: Pass or a clear report of remaining bootstrap blockers.

- [ ] **Step 3: Verify clean worktree**

Run:

```bash
git status --short
```

Expected: Empty or only intended untracked files.

- [ ] **Step 4: Final commit and push**

```bash
git add -A
git commit -m "feat(vm): base bootable NixOS 26.05 KVM VM (BL-004)"
git push
```

Expected: Push succeeds if a remote is configured; otherwise report that the local commit is ready to push.

- [ ] **Step 5: Generate handoff snapshot**

Run:

```bash
python3 scripts/statedd_handoff.py
```

Expected: A handoff message summarizing the current state is printed.

---

## Self-Review

**Spec coverage:**
- Flake-first architecture: Task 2
- NixOS 26.05 pin: Task 2
- KVM VM target: Tasks 8 and 9
- GNOME desktop: Task 5
- User `ff` and Home Manager: Tasks 7 and 8
- Dev tools: Task 4
- disko: Task 8
- Evidence convention: Task 10
- No silent Nix install: Task 1

**Placeholder scan:**
- No TBD, TODO, or "implement later" strings.

**Type consistency:**
- `ff-nixos-replica-vm` is referenced consistently across `flake.nix`, host directory, and evidence path.
- `home/ff/home.nix` matches `users.users.ff` in the host config.
- `system.stateVersion` is `"26.05"` everywhere.

---

## Execution Handoff

Plan complete and saved to `docs/superpowers/plans/2026-06-19-nixos-flake-and-base-vm.md`.

**Two execution options:**

1. **Subagent-Driven (recommended)** — Dispatch a fresh subagent per task, review between tasks, fast iteration.
2. **Inline Execution** — Execute tasks in this session using `executing-plans`, batch execution with checkpoints.

**Which approach?**
