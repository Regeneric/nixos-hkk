{ lib, pkgs, ... }:

{
  programs = {
    bash.enable = lib.mkDefault true;
    zsh.enable = lib.mkDefault true;
    nushell.enable = lib.mkDefault true;
  };

  users.users."hkk" = {
    isNormalUser = true;
    description = "hkk";
    extraGroups = [ "networkmanager" "wheel" ];
    useDefaultShell = false;
    shell = lib.mkDefault pkgs.zsh;
  };
}
