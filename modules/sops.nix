{ config, lib, pkgs, ... }:

let
  cfg = config.hkk.sops.tpm;
  base = "/nix/var/secrets";
  mountPoint = "${base}/age";

  migrate = pkgs.callPackage ../packages/hkk-sops-migrate {
    systemd = config.systemd.package;
    pcrlockPolicy = config.boot.lanzaboote.measuredBoot.pcrlockPolicy;
  };
in
{
  options.hkk.sops.tpm.enable =
    lib.mkEnableOption "TPM protection for the SOPS age identity";

  config = lib.mkMerge [
    {
      environment.systemPackages = with pkgs; [
        sops
        age
        migrate
      ];

      sops = {
        defaultSopsFormat = lib.mkDefault "yaml";

        age = {
          keyFile = lib.mkDefault (
            if cfg.enable
            then "${mountPoint}/age.key"
            else "${base}/age.key"
          );

          generateKey = lib.mkDefault false;
          sshKeyPaths = [];
        };

        gnupg.sshKeyPaths = [];
      };
    }

    (lib.mkIf cfg.enable {
      assertions = [
        {
          assertion =
            config.boot.lanzaboote.enable &&
            config.boot.lanzaboote.measuredBoot.enable;

          message = "SOPS TPM protection requires Lanzaboote Measured Boot.";
        }
      ];

      boot.initrd = {
        systemd.tpm2.enable = true;

        availableKernelModules = [ "loop" ];

        luks.devices.sops-age = {
          device = "/sysroot${base}/age.luks";

          crypttabExtraOpts = [
            "tpm2-device=auto"
            "tpm2-pcrlock=/sysroot${config.boot.lanzaboote.measuredBoot.pcrlockPolicy}"
            "x-initrd.attach"
            "noauto"
            "nofail"
            "password-cache=no"
          ];
        };
      };

      fileSystems.${mountPoint} = {
        device = "/dev/mapper/sops-age";
        fsType = "ext4";
        neededForBoot = true;

        options = [
          "ro"
          "nodev"
          "nosuid"
          "noexec"
        ];
      };
    })
  ];
}
