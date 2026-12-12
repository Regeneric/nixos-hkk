{ lib, ... }:

{
  programs.fastfetch = {
    
    # https://github.com/fastfetch-cli/fastfetch/wiki/Configuration
    settings = {
      general = {
        thread            = lib.mkDefault true;
        processingTimeout = lib.mkDefault 5000;
        detectVersion     = lib.mkDefault false;
        playerName        = "";    # TBC
        dsForceDrm        = lib.mkDefault true;
      };
      logo = {
        type = lib.mkDefault "auto";
      };
      display = {
      
      };
      modules = {
      
      };
    };
  };
}
