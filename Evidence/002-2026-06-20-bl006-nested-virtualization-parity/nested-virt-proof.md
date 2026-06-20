# Nested Virtualization Proof (BL-006)

**Date:** 2026-06-20  
**System:** `ff-nixos-replica-vm` (running inside KVM on `ff-fedora`)  
**Access:** SSH `ff@localhost:2222`

## Environment

```text
$ nixos-version
26.05.20260611.a037402 (Yarara)

$ groups
users wheel networkmanager libvirtd kvm

$ ls -l /dev/kvm
crw-rw-rw- 1 root kvm 10, 232 Jun 20 14:59 /dev/kvm
```

`/dev/kvm` is present and the `ff` user is in both the `libvirtd` and `kvm`
groups.

## KVM Kernel Module Inside the Replica

```text
$ lsmod | grep kvm
kvm_amd               249856  0
ccp                   192512  1 kvm_amd
kvm                  1409024  1 kvm_amd
irqbypass              16384  1 kvm

$ cat /sys/module/kvm_amd/parameters/nested
1
```

The matching vendor module (`kvm_amd`) loaded and nested AMD-V is enabled.

## libvirtd Service

```text
$ systemctl status libvirtd --no-pager
● libvirtd.service - libvirt legacy monolithic daemon
     Loaded: loaded (/etc/systemd/system/libvirtd.service; enabled; preset: ignored)
    Drop-In: /nix/store/0kavp4f722w3b3qw533rz0w6f9jkh6lq-system-units/libvirtd.service.d
             └─overrides.conf
     Active: active (running) since Sat 2026-06-20 14:59:57 CEST
   Main PID: 1282 (.libvirtd-wrapp)
```

## Tool Versions

```text
$ virsh --version
12.2.0

$ qemu-system-x86_64 --version
QEMU emulator version 10.2.2
Copyright (c) 2003-2025 Fabrice Bellard and the QEMU Project developers
```

## virt-host-validate

QEMU checks pass; warnings are expected inside a VM (missing cgroup devices
controller, no IOMMU/SEV).

```text
$ virt-host-validate
  QEMU: Checking for hardware virtualization                                 : PASS (SVM)
  QEMU: Checking if device '/dev/kvm' exists                                 : PASS
  QEMU: Checking if device '/dev/kvm' is accessible                          : PASS
  QEMU: Checking for device '/dev/vhost-net' exists                          : PASS
  QEMU: Checking for device '/dev/net/tun' exists                            : PASS
  QEMU: Checking for cgroup 'cpu' controller support                         : PASS
  QEMU: Checking for cgroup 'cpuacct' controller support                     : PASS
  QEMU: Checking for cgroup 'cpuset' controller support                      : PASS
  QEMU: Checking for cgroup 'memory' controller support                      : PASS
  QEMU: Checking for cgroup 'devices' controller support                     : WARN
  QEMU: Checking for cgroup 'blkio' controller support                       : PASS
  QEMU: Checking for device assignment IOMMU support                         : WARN
  QEMU: Checking for secure guest support                                    : WARN
   LXC: Checking for Linux >= 2.6.26                                         : PASS
   ...
    CH: Checking for hardware virtualization                                 : PASS
    CH: Checking if device '/dev/kvm' exists                                 : PASS
    CH: Checking if device '/dev/kvm' is accessible                          : PASS
```

## CPU Feature Exposure

```text
$ grep -m1 -o 'vmx\|svm' /proc/cpuinfo | sort -u
svm

$ lscpu | grep -i 'virtualization\|hypervisor'
Virtualization:                          AMD-V
Hypervisor vendor:                       KVM
Virtualization type:                     full
```

The guest sees the host's AMD-V (`svm`) capability, which is required for
nested KVM.

## Actual Nested Workload

An Alpine Linux 3.21 `virt` kernel+initrd was downloaded inside the replica and
booted with `-enable-kvm`.  The nested VM reached SeaBIOS and the Linux kernel
boot messages, confirming KVM acceleration is usable inside the NixOS guest.

```text
$ qemu-system-x86_64 -enable-kvm -m 256 -nographic \
    -kernel vmlinuz-virt -initrd initramfs-virt \
    -append "console=ttyS0 alpine_repo="

SeaBIOS (version rel-1.17.0-0-gb52ca86e094d-prebuilt.qemu.org)
...
Booting from ROM...
[    0.000000] Linux version 6.12.81-0-virt ...
[    0.000000] Command line: console=ttyS0 alpine_repo=
[    0.000000] Hypervisor detected: KVM
[    0.000000] kvm-clock: Using msrs 4b564d01 and 4b564d00
[    0.000005] tsc: Detected 4399.996 MHz processor
...
```

The `timeout 20` wrapper stopped the nested VM after capturing the boot
output; the kernel was continuing to boot when the command was terminated.

## Conclusion

Nested KVM acceleration is **proven** inside the NixOS KVM replica:

- `/dev/kvm` exists and is accessible.
- `kvm_amd` loads with `nested=1`.
- `virt-host-validate` reports hardware virtualization PASS.
- A real nested QEMU/KVM guest successfully starts SeaBIOS and boots a Linux
  kernel with KVM detected as the hypervisor.
