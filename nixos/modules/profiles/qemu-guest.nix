# Common configuration for virtual machines running under QEMU (using
# virtio).

{ config, lib, ... }:

{
  boot.initrd.availableKernelModules = [ "virtio_net" "virtio_pci" "virtio_mmio" "virtio_blk" "virtio_scsi" "9p" "9pnet_virtio" ];
  boot.initrd.kernelModules = [ "virtio_balloon" "virtio_console" "virtio_rng" ];

  # Was added in 2014, in c704f6bb4e884c5c5670f08dd3f5daedd18d5772
  # Maybe this refers to https://www.mail-archive.com/debian-bugs-dist@lists.debian.org/msg1306265.html ?
  #boot.initrd.postDeviceCommands = lib.mkIf (!config.boot.initrd.systemd.enable)
  #  ''
  #    # Set the system time from the hardware clock to work around a
  #    # bug in qemu-kvm > 1.5.2 (where the VM clock is initialised
  #    # to the *boot time* of the host).
  #    hwclock -s
  #  '';
}
