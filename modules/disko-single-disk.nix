# Single-disk layout (GPT: 512M ESP + ext4 root), applied by disko at install
# time. disko partitions/formats/mounts from this file AND generates the
# matching `fileSystems` entries, so no host declares `fileSystems` itself.
#
# Each host sets the disk itself:  disko.devices.disk.main.device = "/dev/…";
# WARNING: disko's destroy/format modes wipe that device without asking.
{
  disko.devices.disk.main = {
    type = "disk";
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
