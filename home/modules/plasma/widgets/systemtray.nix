{ lib, ... }:

let
  inherit (lib) mkOption types;
  option = type: mkOption { inherit type; };
in
{
  options.hkk.plasma.widgets.systemtray = {
    name = option types.str;

    config.General = {
      scaleIconsToFit = option types.bool;
      iconSize = option (types.enum [ 0 1 ]);
      iconSpacing = option types.ints.positive;
      reverseIconOrder = option types.bool;
      showAllItems = option types.bool;
      pin = option types.bool;
    };
  };

  config.hkk.plasma.widgets.systemtray = {
    name = lib.mkDefault "org.kde.plasma.systemtray";

    config.General = {
      scaleIconsToFit = lib.mkDefault false;
      iconSize = lib.mkDefault 1;
      iconSpacing = lib.mkDefault 2;
      reverseIconOrder = lib.mkDefault true;
      showAllItems = lib.mkDefault false;
      pin = lib.mkDefault false;
    };
  };
}
