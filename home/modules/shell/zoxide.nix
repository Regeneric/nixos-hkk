{ lib, ... }:

{
  programs.zoxide = {
    options = [ "--cmd" "cd" ];    # Zoxide overrides builtin `cd`
  };
}
