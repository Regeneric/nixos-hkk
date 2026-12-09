{ config, lib, pkgs, ... }:

let
  cfg = config.hkk.snapshotGenerations;

  tool = pkgs.writeShellApplication {
    name = "hkk-rebuild";

    runtimeInputs = [
      config.nix.package
      config.systemd.package
      pkgs.snapper
      pkgs.btrfs-progs
      pkgs.git
      pkgs.jq
      pkgs.coreutils
      pkgs.util-linux
    ];

    excludeShellChecks = [ "SC2016" ];

    text = ''
      export HKK_KEEP=${toString cfg.keep}
      export HKK_MIN_KEEP=${toString cfg.minimum}
      export HKK_FREE=${toString cfg.freePercent}

      case "''${1-}" in
        build|dry-build|dry-run|dry-activate|edit|repl|list-generations|build-image|build-vm|build-vm-with-bootloader)
          exec /run/current-system/sw/bin/nixos-rebuild "$@"
          ;;

        ""|help|-h|--help)
          cat <<'HELP'
      hkk-rebuild ACTION [OPTIONS]

      Native operations (no snapshots):
        build
        dry-build
        dry-run
        dry-activate
        edit
        repl
        list-generations
        build-image
        build-vm
        build-vm-with-bootloader

      Transactional operations:
        switch|boot|test --flake PATH#HOST
        rollback UUID pre|post [switch|boot]
        recover UUID finish|abandon
        list
        status [UUID]
        protect|unprotect UUID
        cleanup [--drop UUID]
        gc

      Offline data rollback:
        hkk-restore (Live ISO)
      HELP
          exit 0
          ;;

        switch|boot|test|rollback|recover|list|status|protect|unprotect|cleanup|gc|guard|boot-complete|cleanup-auto)
          ;;

        *)
          printf 'Unknown action: %s\nUse hkk-rebuild --help\n' "$1" >&2
          exit 2
          ;;
      esac
    '' + builtins.readFile ./scripts/hkk-rebuild.sh;
  };
in
{
  options.hkk.snapshotGenerations = {
    keep = lib.mkOption {
      type = lib.types.ints.positive;
      default = 10;
    };

    minimum = lib.mkOption {
      type = lib.types.ints.positive;
      default = 3;
    };

    freePercent = lib.mkOption {
      type = lib.types.ints.between 0 99;
      default = 20;
    };

    guard = lib.mkEnableOption "guard against unjournaled NixOS activation" // {
      default = true;
    };
  };

  config = {
    assertions = [{
      assertion = cfg.minimum <= cfg.keep;
      message = "hkk.snapshotGenerations.minimum must not exceed keep";
    }];

    environment.systemPackages = [ tool ];

    system.preSwitchChecks.hkk = lib.mkIf cfg.guard ''
      ${lib.getExe tool} guard "$1" "$2"
    '';

    systemd.services.hkk-snapshot-boot = {
      after = [ "multi-user.target" ];
      unitConfig.RequiresMountsFor = "/nix /.snapshots /home/.snapshots";

      serviceConfig = {
        Type = "oneshot";
        ExecStart = "${lib.getExe tool} boot-complete";
      };
    };

    systemd.timers.hkk-snapshot-boot = {
      wantedBy = [ "timers.target" ];

      timerConfig = {
        OnBootSec = "2min";
        OnUnitInactiveSec = "1min";
      };
    };

    systemd.services.hkk-snapshot-cleanup = {
      unitConfig.RequiresMountsFor = "/nix /.snapshots /home/.snapshots";

      serviceConfig = {
        Type = "oneshot";
        ExecStart = "${lib.getExe tool} cleanup-auto";
      };
    };

    systemd.timers.hkk-snapshot-cleanup = {
      wantedBy = [ "timers.target" ];

      timerConfig = {
        OnCalendar = "daily";
        Persistent = true;
      };
    };
  };
}
