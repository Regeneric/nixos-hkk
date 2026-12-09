{ lib, pkgs, ... }:

let
  rgi = pkgs.writeShellApplication {
    name = "rgi";

    runtimeInputs = with pkgs; [
      ripgrep
      fzf
      bat
    ];

    text = ''
      exec fzf --ansi --disabled --query "$*" \
        --with-shell '${pkgs.bash}/bin/bash -c' \
        --prompt 'Search> ' \
        --bind 'start,change:reload:if test -n {q}; then rg --column --line-number --no-heading --color=always --smart-case -- {q} . || true; fi' \
        --delimiter ':' \
        --preview 'bat --color=always --style=numbers --highlight-line {2} -- {1}' \
        --preview-window 'right,60%,+{2}/2' \
        </dev/null
    '';
  };
in
{
  imports = [
    ./shell-aliases.nix
  ];

  home.packages = with pkgs; [
    fd
    bat
    ripgrep
    rgi
  ];

  programs = {
    bash.enable = lib.mkDefault true;
    nushell.enable = lib.mkDefault true;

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

    # https://starship.rs/
    starship = {
      enable = lib.mkDefault true;
      enableZshIntegration = lib.mkDefault true;
      enableBashIntegration = lib.mkDefault true;
      enableNushellIntegration = lib.mkDefault true;
    };

    # https://atuin.sh/
    atuin = {
      enable = lib.mkDefault true;
      enableZshIntegration = lib.mkDefault true;
      enableBashIntegration = lib.mkDefault true;
      enableNushellIntegration = lib.mkDefault true;

      flags = [ "--disable-up-arrow" ];    # Atuin is active only on Ctrl + R

      settings = {
        auto_sync = lib.mkDefault false;
        update_check = lib.mkDefault false;
      };
    };

    # https://zoxide.org/
    zoxide = {
      enable = lib.mkDefault true;
      enableZshIntegration = lib.mkDefault true;
      enableBashIntegration = lib.mkDefault true;
      enableNushellIntegration = lib.mkDefault true;

      # options = [ "--cmd" "cd" ];    # Zoxide overrides builtin `cd`
    };

    # https://github.com/junegunn/fzf
    fzf = {
      enable = lib.mkDefault true;
      enableZshIntegration = lib.mkDefault true;
      enableBashIntegration = lib.mkDefault true;
      enableNushellIntegration = lib.mkDefault true;

      defaultCommand = lib.mkDefault "fd --type f --hidden --exclude .git";
      defaultOptions = [
        "--height=60%"
        "--layout=reverse"
        "--border"
      ];

      historyWidget.command = lib.mkDefault "";

      fileWidget = {
        command = lib.mkDefault "fd --type f --hidden --exclude .git";

        options = [
          "--preview 'bat --color=always --style=numbers --line-range=:300 -- {}'"
          "--preview-window=right,60%"
        ];
      };

      changeDirWidget = {
        command = lib.mkDefault "fd --type d --hidden --exclude .git";

        options = [
          "--preview 'eza --tree --level=2 --color=always --group-directories-first -- {}'"
          "--preview-window=right,60%"
        ];
      };
    };

    # https://eza.rocks/
    eza = {
      enable = lib.mkDefault true;
      enableZshIntegration = lib.mkDefault true;
      enableBashIntegration = lib.mkDefault true;
      enableNushellIntegration = lib.mkDefault false;

      git = lib.mkDefault true;

      extraOptions = [
        "--group-directories-first"
      ];
    };

    # https://direnv.net/
    direnv = {
      enable = lib.mkDefault true;
      enableZshIntegration = lib.mkDefault true;
      enableGitIntegration = lib.mkDefault true;
      nix-direnv.enable = lib.mkDefault true;
    };
  };
}
