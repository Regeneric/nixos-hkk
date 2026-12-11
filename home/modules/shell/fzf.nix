{ lib, ... }:

{
  programs.fzf = {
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
}
