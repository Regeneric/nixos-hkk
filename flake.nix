{
  description = "NixOS hkk configuration";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";

    home-manager.url = "github:nix-community/home-manager/master";
    home-manager.inputs.nixpkgs.follows = "nixpkgs";

    disko.url = "github:nix-community/disko";
    disko.inputs.nixpkgs.follows = "nixpkgs";
  };

  outputs = { self, nixpkgs, home-manager, disko }: {
    nixosConfigurations.hkk-vm = nixpkgs.lib.nixosSystem {
      modules = [
        ./hosts/hkk-vm
        home-manager.nixosModules.home-manager
        disko.nixosModules.disko
      ];
    };
  };
}
