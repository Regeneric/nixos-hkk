{ pkgs }:

pkgs.writeShellApplication {
  name = "hkk-restore";

  runtimeInputs = with pkgs; [
    coreutils
    util-linux
    gnugrep
    jq
    xmlstarlet
    btrfs-progs
    nixos-install
  ];

  excludeShellChecks = [ "SC2016" ];

  text = builtins.readFile ./scripts/hkk-restore.sh;
}
