{
  lib,
  writeShellApplication,
  coreutils,
  diffutils,
  cryptsetup,
  e2fsprogs,
  util-linux,
  systemd,
  pcrlockPolicy,
}:

writeShellApplication {
  name = "hkk-sops-migrate";

  runtimeInputs = [
    coreutils
    diffutils
    cryptsetup
    e2fsprogs
    util-linux
    systemd
  ];

  text = lib.replaceStrings
    [ "@systemd@" "@pcrlockPolicy@" ]
    [ "${systemd}" pcrlockPolicy ]
    (builtins.readFile ./migrate.sh);
}
