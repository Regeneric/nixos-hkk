{ config, lib, ... }:

{
  programs.plasma.configFile."konsolerc" = {
    "".MenuBar = lib.mkDefault "Disabled";

    "Desktop Entry".DefaultProfile = lib.mkDefault "Profile 1.profile";

    General.ConfigVersion = lib.mkDefault 1;

    KonsoleWindow.UseSingleInstance = lib.mkDefault true;

    MainWindow.MenuBar = lib.mkDefault "Disabled";

    MemorySettings.MemoryLimitValue = lib.mkDefault 512;

    "Notification Messages".CloseAllTabs = lib.mkDefault true;

    PrintOptions = {
      PrinterFriendly = lib.mkDefault true;
      ScaleOutput = lib.mkDefault true;
    };

    TabBar.TabBarVisibility = lib.mkDefault "AlwaysHideTabBar";

    UiSettings.ColorScheme = lib.mkDefault "";
  };

  programs.plasma.dataFile."konsole/Profile 1.profile" = {
    Appearance = {
      ColorScheme = lib.mkDefault "DarkPastels";
    };

    "Cursor Options" = {
      CursorShape = lib.mkDefault 2;
    };

    General = {
      Directory = lib.mkDefault config.home.homeDirectory;
      Name = lib.mkDefault "Profile 1";
      Parent = lib.mkDefault "FALLBACK/";
      SemanticInputClick = lib.mkDefault true;
      StartInCurrentSessionDir = lib.mkDefault false;
    };

    Scrolling = {
      ScrollBarPosition = lib.mkDefault 2;
    };

    "Terminal Features" = {
      BlinkingCursorEnabled = lib.mkDefault true;
    };
  };

  programs.plasma.dataFile."konsole/DarkPastels.colorscheme" = {
    Background.Color = lib.mkDefault "44,44,44";
    BackgroundFaint.Color = lib.mkDefault "44,44,44";
    BackgroundIntense.Color = lib.mkDefault "44,44,44";

    Color0.Color = lib.mkDefault "63,63,63";
    Color0Faint.Color = lib.mkDefault "52,52,52";
    Color0Intense.Color = lib.mkDefault "112,144,128";

    Color1.Color = lib.mkDefault "112,80,80";
    Color1Faint.Color = lib.mkDefault "102,72,72";
    Color1Intense.Color = lib.mkDefault "220,163,163";

    Color2.Color = lib.mkDefault "96,180,138";
    Color2Faint.Color = lib.mkDefault "87,163,124";
    Color2Intense.Color = lib.mkDefault "114,213,163";

    Color3.Color = lib.mkDefault "223,175,143";
    Color3Faint.Color = lib.mkDefault "170,133,111";
    Color3Intense.Color = lib.mkDefault "240,223,175";

    Color4.Color = lib.mkDefault "154,184,215";
    Color4Faint.Color = lib.mkDefault "117,141,161";
    Color4Intense.Color = lib.mkDefault "148,191,243";

    Color5.Color = lib.mkDefault "220,140,195";
    Color5Faint.Color = lib.mkDefault "154,98,137";
    Color5Intense.Color = lib.mkDefault "236,147,211";

    Color6.Color = lib.mkDefault "140,208,211";
    Color6Faint.Color = lib.mkDefault "107,159,161";
    Color6Intense.Color = lib.mkDefault "147,224,227";

    Color7.Color = lib.mkDefault "220,220,204";
    Color7Faint.Color = lib.mkDefault "149,149,139";
    Color7Intense.Color = lib.mkDefault "255,255,255";

    Foreground.Color = lib.mkDefault "220,220,204";
    ForegroundFaint.Color = lib.mkDefault "220,220,204";
    ForegroundIntense.Color = lib.mkDefault "220,220,204";

    General = {
      Anchor = lib.mkDefault "0.5,0.5";
      Blur = lib.mkDefault false;
      ColorRandomization = lib.mkDefault false;
      Description = lib.mkDefault "Dark Pastels";
      FillStyle = lib.mkDefault "Tile";
      Opacity = lib.mkDefault 1;
      Wallpaper = lib.mkDefault "";
      WallpaperFlipType = lib.mkDefault "NoFlip";
      WallpaperOpacity = lib.mkDefault 1;
    };
  };
}
