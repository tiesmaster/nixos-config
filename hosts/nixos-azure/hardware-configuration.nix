# Azure is Hyper-V underneath: the initrd needs the vmbus/storvsc/netvsc
# drivers to find the OS disk and the NIC.
{ lib, ... }:
{
  # Hyper-V guest drivers in the initrd + KVP daemon (lets Azure read guest info)
  virtualisation.hypervGuest.enable = true;

  # Kernel output on the serial port too, for Azure's serial console
  # (Boot diagnostics → Serial console) when SSH isn't reachable.
  boot.kernelParams = [ "console=tty1" "console=ttyS0,115200n8" ];

  networking.useDHCP = lib.mkDefault true;
  nixpkgs.hostPlatform = lib.mkDefault "x86_64-linux";
}
