# Disk layout for nixos-lab, applied by disko at install time.
# disko partitions/formats/mounts from this file AND generates the matching
# `fileSystems` entries, so hardware-configuration.nix no longer declares any.
#
# WARNING: `disko --mode destroy,format,mount` wipes `device` without asking.
{
  disko.devices.disk.main = {
    type = "disk";
    device = "/dev/vda";
    content = {
      type = "gpt";
      partitions = {
        ESP = {
          size = "512M";
          type = "EF00"; # EFI System Partition
          content = {
            type = "filesystem";
            format = "vfat";
            extraArgs = [ "-n" "boot" ]; # filesystem label, as in the manual install
            mountpoint = "/boot";
            mountOptions = [ "umask=0077" ];
          };
        };
        root = {
          size = "100%";
          content = {
            type = "filesystem";
            format = "ext4";
            extraArgs = [ "-L" "nixos" ]; # filesystem label, as in the manual install
            mountpoint = "/";
          };
        };
      };
    };
  };
}
