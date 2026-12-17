{ pkgs, ... }:
{
  boot.kernelPackages = pkgs.linuxPackages_latest;

  networking.hostName = "nixos-lab";
  time.timeZone = "Europe/Amsterdam";

  users.users.root.hashedPassword = "!";

  users.users.ties = {
    isNormalUser = true;
    extraGroups = [ "wheel" ];
    openssh.authorizedKeys.keys = [
      "ssh-rsa AAAAB3NzaC1yc2EAAAADAQABAAABgQC/o5etvpAGHXANM9AfP3M8T14MUAf50mDxuesyCga6htEGgh++TWyYBrMG/dg1FQCX0rivnEiNJ5o5HU2dIv66Z9KQpykWnk3fFnFl5EGToId/NWErphLeajzNsy+nrKBtZ/FHKIzG+5ZSHcJ7j7H+nUfMN+cS4Xq8xRe80oeZcnSxOEdUBKGP/V/em/SfQpCXAsIGONdpJuYbOaKjAQqGxNpMKycRefuh4NqlKoSnz3fYoBkjD3KsQ3qeuahzw2BTMtyKCNb5f0HZbdDToWraxqK41B+/QOrjec4wrAixABsgOR0U/PRz3Ypf38KtiLCETwnxK+8LKM66AgH1eLlLsfYjH1qEIpDBmuGEOfn16nuoE4ZBMLNFrbKF2zFW4PvT3QT4bvEX8bbUmwIznybDf/+qqhTE2euEY7t43rbmk3A2iMWd7GTygmTh3sJNjJmanHhv63ck6tFykSgPLCLDCk1Ylkbxnm0yfWSq+NB1S8E6lqgB1MS5Da6tJzy01os= Ties@shuri"
    ];
  };

  security.sudo.wheelNeedsPassword = false;

  services.openssh = {
    enable = true;
    settings = {
      PasswordAuthentication = false;
      KbdInteractiveAuthentication = false;
      PermitRootLogin = "no";
    };
  };

  services.qemuGuest.enable = true;

  programs.tmux = {
    enable = true;
    clock24 = true;
    keyMode = "vi";
  };

  environment.systemPackages = with pkgs; [ vim git ];

  nix.settings.experimental-features = [ "nix-command" "flakes" ];

  # /etc/nixos -> the working copy, so plain `nixos-rebuild` finds flake.nix.
  # `L+` replaces whatever is in the way (e.g. an empty /etc/nixos dir after install).
  systemd.tmpfiles.rules = [ "L+ /etc/nixos - - - - /home/ties/src/nixos-config" ];
}
