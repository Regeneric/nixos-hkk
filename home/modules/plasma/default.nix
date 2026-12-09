{ lib, osConfig, ... }:

{
  imports = [
    ./plasma-look.nix
    ./latte-dock-ng.nix
  ];

  programs.plasma = {
    enable = lib.mkDefault osConfig.services.desktopManager.plasma6.enable;

    overrideConfig = lib.mkDefault true;
    immutableByDefault = lib.mkDefault true;
  };
}
