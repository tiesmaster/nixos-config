{
  description = "NixOS configs for my lab machines";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-26.11";

    disko.url = "github:nix-community/disko/latest";
    disko.inputs.nixpkgs.follows = "nixpkgs";
  };

  outputs = { self, nixpkgs, disko, ... }:
    let
      # One NixOS system per directory in hosts/; every host gets disko and
      # records the git revision it was built from.
      mkHost = name: nixpkgs.lib.nixosSystem {
        modules = [
          disko.nixosModules.disko
          ./hosts/${name}/configuration.nix
          { system.configurationRevision = self.rev or self.dirtyRev or null; }
        ];
      };
    in
    {
      nixosConfigurations = {
        nixos-proxmox = mkHost "nixos-proxmox";
        nixos-azure = mkHost "nixos-azure";
      };
    };
}
