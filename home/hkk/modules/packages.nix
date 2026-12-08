{ lib, ... }:

{
  programs.git.enable = lib.mkDefault true;
  programs.vim.enable = lib.mkDefault true;
}
