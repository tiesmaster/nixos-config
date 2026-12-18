# Shared by every host: users, SSH, sudo, packages, dotfiles bootstrap.
# Host-specific bits (hostname, hardware, disk device) live in hosts/<name>/.
{ pkgs, ... }:
{
  boot.kernelPackages = pkgs.linuxPackages_latest;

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

  programs.tmux = {
    enable = true;
    clock24 = true;
    keyMode = "vi";
  };

  environment.systemPackages = with pkgs; [
    vim
    git
    # dotfiles (chezmoi) and the tools its .bashrc.d snippets use
    chezmoi
    starship
    zoxide
    tere
    kubectl
  ];

  nix.settings.experimental-features = [ "nix-command" "flakes" ];

  # /etc/nixos -> the working copy, so plain `nixos-rebuild` finds flake.nix.
  # `L+` replaces whatever is in the way (e.g. an empty /etc/nixos dir after install).
  systemd.tmpfiles.rules = [ "L+ /etc/nixos - - - - /home/ties/src/nixos-config" ];

  # GitHub's SSH host keys (https://api.github.com/meta → ssh_keys), verified against
  # https://docs.github.com/en/authentication/keeping-your-account-and-data-secure/githubs-ssh-key-fingerprints
  programs.ssh.knownHosts = {
    "github.com-ed25519" = {
      hostNames = [ "github.com" ];
      publicKey = "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIOMqqnkVzrm0SdG6UOoqKLsabgH5C9okWi0dh2l9GKJl";
    };
    "github.com-ecdsa" = {
      hostNames = [ "github.com" ];
      publicKey = "ecdsa-sha2-nistp256 AAAAE2VjZHNhLXNoYTItbmlzdHAyNTYAAAAIbmlzdHAyNTYAAABBBEmKSENjQEezOmxkZMy7opKgwFB9nkt5YRrYMjNuG5N87uRgg6CLrbo5wAdT/y6v0mKV0U2w0WZ2YB/++Tpockg=";
    };
    "github.com-rsa" = {
      hostNames = [ "github.com" ];
      publicKey = "ssh-rsa AAAAB3NzaC1yc2EAAAADAQABAAABgQCj7ndNxQowgcQnjshcLrqPEiiphnt+VTTvDP6mHBL9j1aNUkY4Ue1gvwnGLVlOhGeYrnZaMgRK6+PKCUXaDbC7qtbW8gIkhL7aGCsOr/C56SJMy/BCZfxd1nWzAOxSDPgVsmerOBYfNqltV9/hWCqBywINIR+5dIg6JTJ72pcEpEjcYgXkE2YEFXV1JHnsKgbLWNlhScqb2UmyRkQyytRLtL+38TGxkxCflmO+5Z8CSSNY7GidjMIZ7Q4zMjA2n1nGrlTDkzwDCsw+wqFPGQA179cnfGWOWRVruj16z6XyvxvjJwbz0wQZ75XK5tKSb7FNyeIEs4TT4jk+S4dhPeAUC5y+bDYirYgM4GC7uEnztnZyaVWQ7B381AK4Qdrwt51ZqExKbQpTUNn+EjqoTwvqNj4kqx5QUCI0ThS/YkOxJCXmPUWZbhjpCg56i+2aB6CmK2JGhn57K5mj0MNdBXA4/WnwH6XoPWJzK5Nyu2zB3nAZp+S5hpQs+p1vN1/wsjk=";
    };
  };

  # Bootstrap the working copy on first boot; never touches an existing checkout.
  # Fetch over anonymous HTTPS (public repo, no key needed at boot), push over SSH.
  systemd.services.clone-nixos-config = {
    description = "Clone the nixos-config working copy";
    wantedBy = [ "multi-user.target" ];
    wants = [ "network-online.target" ];
    after = [ "network-online.target" ];
    unitConfig.ConditionPathExists = "!/home/ties/src/nixos-config/.git";
    path = [ pkgs.git ];
    serviceConfig = {
      Type = "oneshot";
      User = "ties";
      Group = "users";
      Restart = "on-failure";
      RestartSec = 10;
    };
    script = ''
      mkdir -p /home/ties/src
      git clone https://github.com/tiesmaster/nixos-config.git /home/ties/src/nixos-config
      git -C /home/ties/src/nixos-config remote set-url --push origin git@github.com:tiesmaster/nixos-config.git
    '';
  };
}
