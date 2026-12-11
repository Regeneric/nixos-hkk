{ config, lib, pkgs, ... }:

let
  cfg    = config.services.strongswan;
  prefix = "vpn/conpeek-prod";
  secret = key: config.sops.placeholder."${prefix}/${key}";

  secretNames = [
    "right"
    "rightsubnet"
    "eap_identity"
    "psk"
    "password"
    "ike"
    "esp"
    "keyexchange"
    "ikelifetime"
    "lifetime"
  ];

  renderSections = type: sections:
    lib.concatStringsSep "\n\n" (
      lib.mapAttrsToList (name: values:
        "${type} ${name}\n" +
        lib.generators.toKeyValue {
          mkKeyValue = key: value: "  ${key} = ${value}";
        } values
      ) sections
    );

  mkHelper = name: operation: pkgs.writeShellApplication {
    name = "hkk-ipsec-${name}";
    text = lib.replaceStrings
      [ "@ipsec@" "@operation@" "@awk@" ]
      [ "${pkgs.strongswan}/sbin/ipsec" operation "${pkgs.gawk}/bin/gawk" ]
      (builtins.readFile ./vpn-ipsec.sh);
  };

  connectHelper    = mkHelper "connect"    "up";
  disconnectHelper = mkHelper "disconnect" "down";
  statusHelper     = mkHelper "status"     "status";

  policy = pkgs.writeTextFile {
    name = "hkk-ipsec-policy";
    destination = "/share/polkit-1/actions/org.hkk.ipsec.policy";
    text = lib.replaceStrings
      [ "@connect@" "@disconnect@" "@status@" ]
      [ 
        "${connectHelper}/bin/hkk-ipsec-connect" 
        "${disconnectHelper}/bin/hkk-ipsec-disconnect"
        "${statusHelper}/bin/hkk-ipsec-status"
      ]
      (builtins.readFile ./vpn-ipsec.policy);
  };
in
{
  config = lib.mkMerge [
    {
      services.strongswan.enable = lib.mkDefault true;
    }

    (lib.mkIf cfg.enable {
      services.strongswan = {
        connections.conpeek-prod = {
          keyexchange  = secret "keyexchange";

          ike          = secret "ike";
          esp          = secret "esp";

          right        = secret "right";
          rightid      = "%any";
          rightsubnet  = secret "rightsubnet";
          rightauth    = "psk";

          left         = "%defaultroute";
          leftsourceip = "%config";
          leftauth     = "eap-mschapv2";
          eap_identity = secret "eap_identity";

          ikelifetime  = secret "ikelifetime";
          lifetime     = secret "lifetime";

          dpddelay     = "30s";
          dpdaction    = "clear";

          auto         = "add";
        };

        secrets = [
          config.sops.templates."ipsec.secrets".path
        ];
      };

      sops.secrets = lib.genAttrs
        (map (key: "${prefix}/${key}") secretNames)
        (_: {
          sopsFile = ../../secrets/common.yaml;
          mode = "0400";
        });

      sops.templates."ipsec.conf" = {
        mode = "0400";
        restartUnits = [ "strongswan.service" ];

        content = lib.concatStringsSep "\n\n" [
          (renderSections "config" { setup = cfg.setup; })
          (renderSections "conn" cfg.connections)
          (renderSections "ca" cfg.ca)
        ];
      };

      sops.templates."ipsec.secrets" = {
        mode = "0400";
        restartUnits = [ "strongswan.service" ];

        content = ''
          : PSK "${secret "psk"}"
          ${secret "eap_identity"} : EAP "${secret "password"}"
        '';
      };

      systemd.services.strongswan.serviceConfig.ExecStart = lib.mkForce "${pkgs.strongswan}/sbin/ipsec start --nofork --conf ${config.sops.templates."ipsec.conf".path}";
      security.polkit = {
        enable              = lib.mkDefault true;
        enablePkexecWrapper = lib.mkDefault true;
      };

      environment.etc = {
        "strongswan.conf".source = config.systemd.services.strongswan.environment.STRONGSWAN_CONF;
        "polkit-1/rules.d/05-hkk-ipsec.rules".source = ./vpn-ipsec.rules;
      };

      environment.systemPackages = [
        pkgs.strongswan
        connectHelper
        disconnectHelper
        statusHelper
        policy
      ];
    })
  ];
}
