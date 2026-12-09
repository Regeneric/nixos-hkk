{ pkgs, lib, ... }:

{
  fonts = {
    fontconfig.enable = lib.mkDefault true;

    packages = with pkgs; [
      noto-fonts
      noto-fonts-color-emoji
      nerd-fonts.jetbrains-mono
    ];
  };
}
