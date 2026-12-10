{ config, lib, pkgs, ... }:

let 
  konsole = pkgs.kdePackages.konsole;
  konsoleWrap = pkgs.symlinkJoin {
    name  = "konsole-wrap";
    paths = [ konsole ];
    nativeBuildInputs = [ pkgs.makeWrapper ];

    postBuild = ''
      rm "$out/bin/konsole"
      makeWrapper ${konsole}/bin/konsole "$out/bin/konsole" --add-flags "--hide-toolbars"
    '';

    inherit (konsole) meta;
  };
in
{
  config = lib.mkIf config.services.desktopManager.plasma6.enable {
    environment.plasma6.excludePackages = [ konsole ];
    environment.systemPackages = [ konsoleWrap ];
  };
}
