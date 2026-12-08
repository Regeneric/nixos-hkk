{ lib, ... }:

{
  networking.firewall.enable = lib.mkDefault true;
  networking.nftables.enable = lib.mkDefault true;
}
