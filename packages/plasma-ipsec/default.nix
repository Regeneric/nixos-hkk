{ stdenvNoCC }:


stdenvNoCC.mkDerivation {
  pname   = "plasma-ipsec";
  version = "1.0.0";

  src       = ./.;
  dontBuild = true;

  installPhase = ''
    runHook preInstall

    target="$out/share/plasma/plasmoids/org.hkk.ipsec"

    mkdir -p "$target"
    cp metadata.json "$target/"
    cp -r contents "$target/"

    runHook postInstall
  '';
}
