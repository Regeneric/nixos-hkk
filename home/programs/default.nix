{ lib, pkgs, ... }:

{
  imports = [
    ./discord.nix
  ];

  home.packages = with pkgs; [];

  programs = {
    git.enable     = lib.mkDefault true;
    vim.enable     = lib.mkDefault true;
    htop.enable    = lib.mkDefault true;
    vesktop.enable = lib.mkDefault true;
  };
}
