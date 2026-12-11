{ lib, pkgs, ... }:

{
  imports = [
    ./sops-tpm
  ];

  environment.systemPackages = with pkgs; [
    sops
    age
  ];

  sops = {
    defaultSopsFormat = lib.mkDefault "yaml";

    age = {
      keyFile = lib.mkDefault "/nix/var/secrets/age.key";
      generateKey = lib.mkDefault false;
      sshKeyPaths = [];
    };

    gnupg.sshKeyPaths = [];
  };
}
