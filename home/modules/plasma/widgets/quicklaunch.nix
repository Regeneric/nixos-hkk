{ lib, pkgs, ... }:

let
  inherit (lib) mkOption types;
  option = type: mkOption { inherit type; };
in
{
  options.hkk.plasma.widgets.quicklaunch = {
    name = option types.str;

    config.General = {
      launcherUrls = option (types.listOf types.str);
      maxSectionCount = option types.ints.positive;
    };
  };

  config.hkk.plasma.widgets.quicklaunch = {
    name = lib.mkDefault "org.kde.plasma.quicklaunch";

    config.General = {
      launcherUrls = lib.mkDefault [
        "file://${pkgs.kdePackages.dolphin}/share/applications/org.kde.dolphin.desktop"
        "file://${pkgs.kdePackages.konsole}/share/applications/org.kde.konsole.desktop"
      ];

      maxSectionCount = lib.mkDefault 1;
    };
  };
}
