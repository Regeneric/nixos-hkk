{ config, lib, pkgs, ... }:

let
  cfg = config.hkk.sops.tpm;
  measuredBoot = config.boot.lanzaboote.measuredBoot;

  base = "/nix/var/secrets";
  mountPoint = "${base}/age";
  keyFile = "/run/hkk-sops-age.key";

  provision = pkgs.writeShellApplication {
    name = "hkk-sops-tpm-provision";

    runtimeInputs = with pkgs; [
      coreutils
      diffutils
      cryptsetup
      e2fsprogs
      util-linux
      config.systemd.package
    ];

    text = lib.replaceStrings
      [
        "@systemd@"
        "@pcrlockPolicy@"
      ]
      [
        "${config.systemd.package}"
        measuredBoot.pcrlockPolicy
      ]
      (builtins.readFile ./provision.sh);
  };

  selectKey = pkgs.writeShellApplication {
    name = "hkk-sops-tpm-select-key";

    runtimeInputs = with pkgs; [
      coreutils
      util-linux
    ];

    text = lib.replaceStrings
      [
        "@initrdSystemd@"
        "@pcrlockPolicy@"
      ]
      [
        "${config.boot.initrd.systemd.package}"
        measuredBoot.pcrlockPolicy
      ]
      (builtins.readFile ./select-key.sh);
  };

  secretPaths = lib.mapAttrsToList
    (_: secret: secret.path)
    config.sops.secrets;

in
{
  options.hkk.sops.tpm.enable =
    lib.mkEnableOption "TPM protection for the SOPS age identity" // {
      default = true;
    };

  config = lib.mkIf cfg.enable {
    assertions = [
      {
        assertion =
          config.boot.lanzaboote.enable &&
          measuredBoot.enable;

        message = "SOPS TPM protection requires Lanzaboote Measured Boot.";
      }
      {
        assertion =
          !config.sops.useSystemdActivation &&
          !config.systemd.sysusers.enable &&
          !config.services.userborn.enable;

        message = "SOPS TPM currently requires activation-based user and secret management.";
      }
    ];

    sops.age.keyFile = keyFile;

    boot.initrd = {
      kernelModules = [
        "loop"
        "ext4"
      ];

      systemd = {
        tpm2.enable = true;

        storePaths = [
          "${lib.getExe selectKey}"
          pkgs.runtimeShell
          (lib.getBin pkgs.coreutils)
          (lib.getBin pkgs.util-linux)
        ];

        services.hkk-sops-age-mount = {
          description = "Unlock and mount TPM-protected SOPS identity";

          requiredBy = [ "initrd.target" ];

          before = [ "initrd.target" ];

          after = [
            "initrd-fs.target"
            "tpm2.target"
          ];

          unitConfig = {
            DefaultDependencies = false;
            RequiresMountsFor = "/sysroot${base}";
          };

          serviceConfig = {
            Type = "oneshot";
            ExecStart = "${lib.getExe selectKey} mount";
            TimeoutStartSec = "infinity";
          };
        };
      };
    };

    fileSystems.${mountPoint} = {
      device = "/dev/mapper/sops-age";
      fsType = "ext4";
      noCheck = true;

      options = [
        "noauto"
        "ro"
        "nodev"
        "nosuid"
        "noexec"
      ];
    };

    system.activationScripts = {
      hkkSopsAgeKey = lib.stringAfter [ "specialfs" ] ''
        ${lib.getExe selectKey} select
      '';

      setupSecretsForUsers.deps = [ "hkkSopsAgeKey" ];
      setupSecrets.deps = [ "hkkSopsAgeKey" ];
    };

    systemd.services.hkk-sops-tpm-provision = {
      description = "Provision or finalize TPM-protected SOPS identity";

      wantedBy = [ "multi-user.target" ];

      requires = [
        "systemd-pcrlock-make-policy.service"
      ];

      after = [
        "local-fs.target"
        "systemd-pcrlock-make-policy.service"
      ];

      before = [
        "display-manager.service"
      ];

      unitConfig = {
        RequiresMountsFor = base;
        ConditionSecurity = "uefi-secureboot";
      };

      serviceConfig = {
        Type = "oneshot";

        ExecStart = lib.getExe provision + " " +
          lib.escapeShellArgs secretPaths;

        TimeoutStartSec = "infinity";
      };
    };
  };
}
