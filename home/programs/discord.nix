{ pkgs, lib, ... }:

{
  programs.discord = {
    package = lib.mkDefault (pkgs.discord.override {
      withVencord = true;
    });

    settings = {
      SKIP_HOST_UPDATE = lib.mkDefault true;
    };
  };
}
