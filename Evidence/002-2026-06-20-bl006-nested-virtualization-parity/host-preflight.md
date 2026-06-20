# Host Virtualization Preflight (BL-006)

**Host:** `ff-fedora`  
**Date:** 2026-06-20  
**Purpose:** Verify the Fedora host exposes nested virtualization to the NixOS KVM replica.

## Host CPU

```text
Model name: AMD Ryzen 9 7900X3D 12-Core Processor
Virtualization: AMD-V
CPU flags include svm (AMD-V)
```

## KVM Kernel Modules

```text
kvm_amd               270336  0
kvm                  1552384  1 kvm_amd
irqbypass              16384  1 kvm
```

## Nested Virtualization

```text
$ cat /sys/module/kvm_amd/parameters/nested
1
```

Nested AMD-V (SVM) is **enabled** on the host.

## /dev/kvm

```text
crw-rw-rw-. 1 root kvm 10, 232 Jun 20 14:07 /dev/kvm
```

The host KVM device is present and world-accessible.

## Host-Side Prerequisites for the Replica VM

- KVM acceleration is available (`/dev/kvm` exists).
- Nested virtualization is enabled (`kvm_amd nested=1`).
- The replica VM is launched with `-cpu host` via `QEMU_OPTS` so the guest sees
  the host CPU and can load its own `kvm-amd` module.
- No Fedora-side kernel parameter changes were required; nested virt was already
  enabled.

## Honest Notes

- The host exposes `svm` to the guest only when the VM is started with CPU host
  passthrough (`-cpu host`).  The default `nixos-rebuild build-vm` runner uses
  `-cpu max`, which does not expose nested virt, so the launch command must
  override it.
- IOMMU / device assignment is not required for this slice and is intentionally
  out of scope.
