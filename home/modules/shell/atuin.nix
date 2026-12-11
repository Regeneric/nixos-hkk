{ lib, ... }:

{
  programs.atuin = {
    flags = [ "--disable-up-arrow" ];    # Atuin is active only on Ctrl + R

    settings = {
      auto_sync = lib.mkDefault false;
      update_check = lib.mkDefault false;
    };
  };
}
