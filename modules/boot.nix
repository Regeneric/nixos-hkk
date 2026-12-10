{ pkgs, lib, ... }: 

{
  boot.loader.systemd-boot.enable = true;
  boot.loader.efi.canTouchEfiVariables = true;
  boot.kernelPackages = lib.mkDefault pkgs.linuxPackages_latest;    # Use latest kernel

  boot.initrd.systemd.enable = lib.mkDefault true;
}
