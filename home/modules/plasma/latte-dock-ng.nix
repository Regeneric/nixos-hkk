{ config, lib, latteDockPackage, ... }:

{
  config = lib.mkIf config.programs.plasma.enable {
    home.packages = [
      latteDockPackage
    ];
  };
}
