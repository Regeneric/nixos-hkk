{
  description = "NixOS hkk configuration";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";

    home-manager.url = "github:nix-community/home-manager/master";
    home-manager.inputs.nixpkgs.follows = "nixpkgs";

    disko.url = "github:nix-community/disko";
    disko.inputs.nixpkgs.follows = "nixpkgs";

    sops-nix.url = "github:Mic92/sops-nix";
    sops-nix.inputs.nixpkgs.follows = "nixpkgs";

    lanzaboote.url = "github:nix-community/lanzaboote/v1.2.0";
    lanzaboote.inputs.nixpkgs.follows = "nixpkgs";

    plasma-manager.url = "github:nix-community/plasma-manager";
    plasma-manager.inputs.nixpkgs.follows = "nixpkgs";
    plasma-manager.inputs.home-manager.follows = "home-manager";
  };

  outputs = { 
    self, 
    nixpkgs, 
    home-manager, 
    disko, 
    sops-nix, 
    lanzaboote, 
    plasma-manager
  } :
  let
    patchedLanzaboote = nixpkgs.legacyPackages.x86_64-linux.applyPatches {
      name    = "lanzaboote-strict";
      src     = lanzaboote.outPath;
      patches = [ ./patches/lanzaboote.patch ];
    }; 

    lanzabooteModule = { pkgs, lib, ... }: {
      imports = [ "${patchedLanzaboote}/nix/modules/lanzaboote.nix" ];

      boot.lanzaboote.package = lib.mkDefault lanzaboote.packages.${pkgs.stdenv.hostPlatform.system}.lzbt;
    };
  in {
    nixosConfigurations.hkk-vm = nixpkgs.lib.nixosSystem {
      modules = [
        ./hosts/hkk-vm
        home-manager.nixosModules.home-manager
        disko.nixosModules.disko
        sops-nix.nixosModules.sops
        # lanzaboote.nixosModules.lanzaboote
        lanzabooteModule

        {
          home-manager.sharedModules = [
            plasma-manager.homeModules.plasma-manager
          ]; 
        }
      ];
    };

    nixosConfigurations.hkk-tp = nixpkgs.lib.nixosSystem {
      modules = [
        ./hosts/hkk-tp
        home-manager.nixosModules.home-manager
        disko.nixosModules.disko
        sops-nix.nixosModules.sops
        # lanzaboote.nixosModules.lanzaboote
        lanzabooteModule

        {
          home-manager.sharedModules = [
            plasma-manager.homeModules.plasma-manager
          ];
        }
      ];
    };

    packages.x86_64-linux = {
      hkk-restore = import ./packages/hkk-restore {
        pkgs = nixpkgs.legacyPackages.x86_64-linux;
      };
    };
  };
}
