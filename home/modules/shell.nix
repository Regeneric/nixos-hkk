{ lib, ... }:

{
  programs = {
    zsh = {
      enable = lib.mkDefault true;
      enableCompletion = lib.mkDefault true;
      autosuggestion.enable = lib.mkDefault true;
      syntaxHighlighting.enable = lib.mkDefault true;
    };

    starship = {
      enable = lib.mkDefault true;
      enableZshIntegration = lib.mkDefault true;
    };
  };
}
