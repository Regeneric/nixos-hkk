{ lib, pkgs, ... }:

{
  home.packages = [
    pkgs.whitesur-kde
  ];

  programs.plasma = {
    workspace = {
      theme = lib.mkDefault "WhiteSur-dark";
      colorScheme = lib.mkDefault "BreezeDark";
      iconTheme = lib.mkDefault "breeze-dark";

      cursor = {
        theme = lib.mkDefault "Breeze_Snow";
        size = lib.mkDefault 24;
      };
    };

    kwin = {
      borderlessMaximizedWindows = lib.mkDefault true;
    };

    fonts = {
      general = {
        family = lib.mkDefault "Noto Sans";
        pointSize = lib.mkDefault 10;
      };

      fixedWidth = {
        family = lib.mkDefault "JetBrainsMono Nerd Font Mono";
        pointSize = lib.mkDefault 10;
      };

      small = {
        family = lib.mkDefault "Noto Sans";
        pointSize = lib.mkDefault 8;
      };

      toolbar = {
        family = lib.mkDefault "Noto Sans";
        pointSize = lib.mkDefault 10;
      };

      menu = {
        family = lib.mkDefault "Noto Sans";
        pointSize = lib.mkDefault 10;
      };

      windowTitle = {
        family = lib.mkDefault "Noto Sans";
        pointSize = lib.mkDefault 10;
      };
    };
  };
}
