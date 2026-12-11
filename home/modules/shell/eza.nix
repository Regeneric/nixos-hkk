{ lib, ... }:

{
  programs.eza = {
    git = lib.mkDefault true;

    extraOptions = [
      "--group-directories-first"
    ];
  };
}
