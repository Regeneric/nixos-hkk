{ lib, osConfig, ... }:

{
  imports = [
    ./kwallet.nix
    ./plasma-look.nix
    ./plasma-panels.nix
  ];

  programs.plasma = {
    enable = lib.mkDefault osConfig.services.desktopManager.plasma6.enable;

    overrideConfig = lib.mkDefault true;
    immutableByDefault = lib.mkDefault true;
  };
}
