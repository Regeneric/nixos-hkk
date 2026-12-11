{ lib
, writeShellApplication
, symlinkJoin
, systemd
, pcrs
, pcrlockDirectory
, pcrlockPolicy
}:

let
  pcrArgs = values:
    lib.escapeShellArgs (map (pcr: "--pcr=${toString pcr}") values);

  mkScript = name: writeShellApplication {
    inherit name;

    text = lib.replaceStrings
      [
        "@pcrlock@"
        "@policy@"
        "@policyArgs@"
        "@pcrArgs@"
      ]
      [
        "${systemd}/lib/systemd/systemd-pcrlock"
        pcrlockPolicy
        (lib.escapeShellArgs [
          "--components=/etc/pcrlock.d"
          "--components=${pcrlockDirectory}"
          "--policy=${pcrlockPolicy}"
          "--location=770"
          "--strict=yes"
        ])
        (pcrArgs pcrs)
      ]
      (builtins.readFile (./. + "/${name}.sh"));
  };
in
symlinkJoin {
  name = "hkk-tpm";

  paths = [
    (mkScript "hkk-tpm-prepare")
    (mkScript "hkk-tpm-recover")
  ];
}
