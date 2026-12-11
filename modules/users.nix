{ config, lib, pkgs, ... }:

{
  programs = {
    bash.enable = lib.mkDefault true;
    zsh.enable = lib.mkDefault true;
    nushell.enable = lib.mkDefault true;
  };

  sops.secrets = {
    hkk-password.neededForUsers = true;
    root-password.neededForUsers = true;
  };

  users = {
    mutableUsers = lib.mkDefault false;

    users = {
      root = {
        hashedPasswordFile = config.sops.secrets.root-password.path;
        shell              = config.users.users.hkk.shell;
      };

      hkk = {
        isNormalUser    = true;
        description     = "hkk";
        extraGroups     = [ "networkmanager" "wheel" ];
        useDefaultShell = false;
        shell           = lib.mkDefault pkgs.zsh;

        hashedPasswordFile = config.sops.secrets.hkk-password.path;
      };
    };
  };
}
