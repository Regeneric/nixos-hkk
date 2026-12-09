{ config, lib, ... }:

let
  user = config.users.users.hkk;

  keys = [
    "ansible"
    "conpeek-worker"
    "cpk"
    "id_ed25519"
  ];

  files = keys ++ map (key: "${key}.pub") keys;
in
{
  systemd.tmpfiles.rules = [
    "d ${user.home}/.ssh 0700 ${user.name} ${user.group} -"
  ];

  sops.secrets = lib.listToAttrs (
    map (file: {
      name = "ssh-${file}";

      value = {
        sopsFile = ../secrets/common.yaml;
        owner = user.name;
        group = user.group;
        mode = if lib.hasSuffix ".pub" file then "0644" else "0400";
        path = "${user.home}/.ssh/${file}";
      };
    }) files
  ) // {
    ssh-config = {
      sopsFile = ../secrets/ssh-config.enc;
      format = "binary";
      owner = user.name;
      group = user.group;
      mode = "0400";
      path = "${user.home}/.ssh/config";
    };
  };
}
