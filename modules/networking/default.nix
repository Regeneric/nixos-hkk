{ lib, ... }:

{
  imports = [
    ./vpn-ipsec.nix
  ];

  networking.networkmanager.enable = lib.mkDefault true;

  # networking.wireless.enable = true;    # Enables wireless support via wpa_supplicant.
}
