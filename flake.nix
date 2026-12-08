{
  description = "NixOS hkk configuration";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/c8885d2a398f53541d10ffc942829889bb43c941";
    home-manager.url = "github:nix-community/home-manager/release-26.11";
    home-manager.inputs.nixpkgs.follows = "nixpkgs";
  };

  outputs = { self, nixpkgs, home-manager }: {
    nixosConfigurations.hkk-vm = nixpkgs.lib.nixosSystem {
      modules = [
        ./hosts/hkk-vm
        home-manager.nixosModules.home-manager
      ];
    };
  };
}
