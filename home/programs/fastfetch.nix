{ lib, ... }:

{
  programs.fastfetch = {
    
    # https://github.com/fastfetch-cli/fastfetch/wiki/Configuration
    settings = {
      general = {
        thread            = lib.mkDefault true;
        escapeBedrock     = lib.mkDefault false;
        playerName        = "spotify";
        dsForceDrm        = lib.mkDefault false;
        processingTimeout = lib.mkDefault 5000;
        detectVersion     = lib.mkDefault false;
      };

      logo = {
        type                = lib.mkDefault "kitty";
        source              = lib.mkDefault "${../../assets/fastfetch/logo1.png}";
        width               = lib.mkDefault 64;
        height              = lib.mkDefault 18;
        position            = lib.mkDefault "left";
        
        padding = {
          top               = lib.mkDefault 1;
          bottom            = lib.mkDefault 0;
          left              = lib.mkDefault 2;
          right             = lib.mkDefault 4;
        };

        printRemaining      = lib.mkDefault true;
        preserveAspectRatio = lib.mkDefault true;    # iTerm protocol only
        cache               = lib.mkDefault true;
        animationFrame      = lib.mkDefault 1;
      };

      display = {
        stat = lib.mkDefault false;
        pipe = lib.mkDeafult 
      };

      # modules = {};
    };
  };
}
