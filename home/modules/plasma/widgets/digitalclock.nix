{ lib, ... }:

let
  inherit (lib) mkOption types;
  option = type: mkOption { inherit type; };
in
{
  options.hkk.plasma.widgets.digitalclock = {
    name = option types.str;

    config.Appearance = {
      showDate = option types.bool;
      dateFormat = option (types.enum [ "shortDate" "longDate" "isoDate" "custom" ]);
      customDateFormat = option types.str;
      dateDisplayFormat = option (types.enum [ 0 1 2 ]);

      showSeconds = option (types.enum [ 0 1 2 ]);
      use24hFormat = option (types.enum [ 0 1 2 ]);

      autoFontAndSize = option types.bool;
      fontFamily = option types.str;
      fontSize = option types.ints.positive;
      fontWeight = option (types.ints.between 1 1000);
      fontStyleName = option types.str;
      boldText = option types.bool;
      italicText = option types.bool;

      showLocalTimezone = option types.bool;
      displayTimezoneFormat = option (types.enum [ 0 1 2 ]);
      selectedTimeZones = option (types.listOf types.str);
      lastSelectedTimezone = option types.str;
      wheelChangesTimezone = option types.bool;

      showWeekNumbers = option types.bool;
      firstDayOfWeek = option (types.ints.between (-1) 6);
      enabledCalendarPlugins = option (types.listOf types.str);

      pin = option types.bool;
    };
  };

  config.hkk.plasma.widgets.digitalclock = {
    name = lib.mkDefault "org.kde.plasma.digitalclock";

    config.Appearance = {
      showDate = lib.mkDefault true;
      dateFormat = lib.mkDefault "custom";
      customDateFormat = lib.mkDefault "dd.MM.yyyy";
      dateDisplayFormat = lib.mkDefault 2;

      showSeconds = lib.mkDefault 0;
      use24hFormat = lib.mkDefault 2;

      autoFontAndSize = lib.mkDefault false;
      fontFamily = lib.mkDefault "";
      fontSize = lib.mkDefault 10;
      fontWeight = lib.mkDefault 400;
      fontStyleName = lib.mkDefault "Bold";
      boldText = lib.mkDefault true;
      italicText = lib.mkDefault false;

      showLocalTimezone = lib.mkDefault false;
      displayTimezoneFormat = lib.mkDefault 0;
      selectedTimeZones = lib.mkDefault [ "Local" ];
      lastSelectedTimezone = lib.mkDefault "Local";
      wheelChangesTimezone = lib.mkDefault false;

      showWeekNumbers = lib.mkDefault true;
      firstDayOfWeek = lib.mkDefault 1;
      enabledCalendarPlugins = lib.mkDefault [];

      pin = lib.mkDefault false;
    };
  };
}
