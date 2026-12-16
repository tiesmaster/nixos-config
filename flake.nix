{
  description = "NixOS config for nixos-lab";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-26.05";
  };

  outputs = { self, nixpkgs, ... }: {
    nixosConfigurations.nixos-lab = nixpkgs.lib.nixosSystem {
      modules = [ ./configuration.nix ];
    };
  };
}
