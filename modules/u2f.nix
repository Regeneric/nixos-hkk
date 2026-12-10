{ config, lib, ... }:

let
  sudo = config.security.pam.services.sudo;
  auth_order = {
    u2f = {
      enable  = lib.mkDefault true;
      control = "sufficient";
    };

    # Ask for FIDO key only when password is correct
    rules.auth = lib.mkIf sudo.u2f.enable {
      unix.control = lib.mkForce "requisite";
      u2f.order    = sudo.rules.auth.unix.order + 10;
      deny.order   = sudo.rules.auth.u2f.order  + 10;
    };
  };
in
{
  security.pam.u2f = {
    control = lib.mkDefault "required";
    settings = {
      authfile = lib.mkDefault "/etc/u2f-mappings";
      origin   = lib.mkDefault "pam://nixos-hkk";
      appid    = lib.mkDefault "pam://nixos-hkk";
      cue      = lib.mkDefault true;
    };
  };

  environment.etc."u2f-mappings" = {
    source = ../secrets/u2f-mappings;
    mode   = "0400";
  };

  security.pam.services.sudo = auth_order;
  security.pam.services.su   = auth_order;

  security.sudo.extraConfig = lib.mkIf sudo.u2f.enable ''
    Defaults timestamp_timeout=0
  '';
}
