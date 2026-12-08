{ lib, ... }:

{
  programs = {
    zsh = {
      enable = lib.mkDefault true;
      enableCompletion = lib.mkDefault true;
      autosuggestion.enable = lib.mkDefault true;
      syntaxHighlighting.enable = lib.mkDefault true;

      initContent = ''
        bindkey '^[[1;5D' backward-word
        bindkey '^[[1;5C' forward-word
      '';
    };

    starship = {
      enable = lib.mkDefault true;
      enableZshIntegration = lib.mkDefault true;
    };

    atuin = {
      enable = lib.mkDefault true;
      enableZshIntegration = lib.mkDefault true;

      flags = [ "--disable-up-arrow" ];    # Atuin is active only on Ctrl + R

      settings = {
        auto_sync = lib.mkDefault false;
        update_check = lib.mkDefault false;
      };
    };

    zoxide = {
      enable = lib.mkDefault true;
      enableZshIntegration = lib.mkDefault true;

      # options = [ "--cmd" "cd" ];    # Zoxide overrides builtin `cd`
    };

    fzf = {
      enable = lib.mkDefault true;
      enableZshIntegration = lib.mkDefault true;

      historyWidget.command = lib.mkDefault "";
    };
  };
}
