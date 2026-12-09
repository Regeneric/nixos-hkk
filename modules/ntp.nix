{ lib, ... }:

{
  services.timesyncd.enable = lib.mkDefault true;

  networking.timeServers = lib.mkDefault [
    "0.nixos.pool.ntp.org"
    "1.nixos.pool.ntp.org"
    "2.nixos.pool.ntp.org"
    "3.nixos.pool.ntp.org"
  ];
}
