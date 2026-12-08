{ lib, ... }:

{
  zramSwap = {
    enable = lib.mkDefault true;
    algorithm = lib.mkDefault "zstd";
    memoryPercent = lib.mkDefault 50;
    priority = lib.mkDefault 100;
  };

  boot.kernel.sysctl."vm.swappiness" = lib.mkDefault 60;
}
