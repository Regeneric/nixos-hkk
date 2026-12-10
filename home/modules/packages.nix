{ lib, pkgs, ... }:

{
  programs = {
    git.enable     = lib.mkDefault true;
    vim.enable     = lib.mkDefault true;
    htop.enable    = lib.mkDefault true;
    discord.enable = lib.mkDefault true;
  };
}
