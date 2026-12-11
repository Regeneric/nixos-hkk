{ lib, ... }:

{
  programs.starship = {
    presets = lib.mkDefault [ "gruvbox-rainbow" ];
  };
}
