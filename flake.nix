{
  description = "NixOS config for nixos-lab";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-26.11";

    disko.url = "github:nix-community/disko/latest";
    disko.inputs.nixpkgs.follows = "nixpkgs";
  };

  outputs = { self, nixpkgs, disko, ... }: {
    nixosConfigurations.nixos-lab = nixpkgs.lib.nixosSystem {
      modules = [
        disko.nixosModules.disko
        ./disko.nix
        ./configuration.nix
        { system.configurationRevision = self.rev or self.dirtyRev or null; }
      ];
    };
  };
}
