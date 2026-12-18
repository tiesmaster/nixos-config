# Azure VM (Gen2 / UEFI, Trusted Launch with Secure Boot OFF so kexec works).
# Installed with nixos-anywhere from a stock Ubuntu VM.
{
  imports = [
    ./hardware-configuration.nix
    ../../modules/common.nix
    ../../modules/disko-single-disk.nix
  ];

  networking.hostName = "nixos-azure";

  # OS disk on Hyper-V SCSI (Standard_D4s_v5 has no temp disk, so this is the only disk).
  # Check with `lsblk` on the Ubuntu VM before installing.
  disko.devices.disk.main.device = "/dev/sda";

  boot.loader.systemd-boot.enable = true;
  # Azure manages the VM's UEFI boot entries; rely on the removable-media
  # fallback path (EFI/BOOT/BOOTX64.EFI) instead of writing NVRAM variables.
  boot.loader.efi.canTouchEfiVariables = false;

  system.stateVersion = "26.11";
}
