{ config, lib, pkgs, ... }:

let
  cfg = config.boot.lanzaboote;
  pki = cfg.pkiBundle;

  key = name: {
    privkey = "${pki}/keys/${name}/${name}.key";
    pubkey  = "${pki}/keys/${name}/${name}.pem";
    type    = "file";
  };
in
{
  boot.lanzaboote = {
    enable             = lib.mkDefault true;
    pkiBundle          = lib.mkDefault "/nix/var/secrets/secureboot";
    configurationLimit = lib.mkDefault (if cfg.measuredBoot.enable then 4 else 10);

    allowUnsigned           = false;
    autoGenerateKeys.enable = false;
    autoEnrollKeys.enable   = false;

    measuredBoot = {
      enable                 = lib.mkDefault true;
      pcrs                   = lib.mkDefault [ 0 1 4 7 ];
      autoCryptenroll.enable = lib.mkDefault false;
    };
  };

  boot.loader.systemd-boot.enable = lib.mkIf cfg.enable (lib.mkForce false);

  environment.systemPackages = [
    pkgs.sbctl
  ] ++ lib.optionals (cfg.enable && cfg.measuredBoot.enable) [
    (pkgs.callPackage ../packages/hkk-tpm {
      systemd = config.systemd.package;
      inherit (cfg.measuredBoot) pcrs pcrlockDirectory pcrlockPolicy;
    })
  ];

  environment.etc."sbctl/sbctl.conf".source = 
    (pkgs.formats.yaml {}).generate "sbctl.conf" {
      keydir     = "${pki}/keys";
      guid       = "${pki}/GUID";
      files_db   = "${pki}/files.json";
      bundles_db = "${pki}/bundles.json";

      keys = {
        pk  = key "PK";
        kek = key "KEK";
        db  = key "db";
      };
    };
}
