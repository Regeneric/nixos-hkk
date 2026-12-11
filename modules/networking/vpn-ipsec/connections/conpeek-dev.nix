{ secret }:

{
  keyexchange    = secret "conpeek-dev" "keyexchange";

  ike            = secret "conpeek-dev" "ike";
  esp            = secret "conpeek-dev" "esp";

  aggressive     = "yes";

  right          = secret "conpeek-dev" "right";
  rightid        = secret "conpeek-dev" "rightid";
  rightsubnet    = secret "conpeek-dev" "rightsubnet";
  rightauth      = "psk";

  left           = "%defaultroute";
  leftsourceip   = "%config";
  leftauth       = "psk";
  leftauth2      = "xauth";
  xauth          = "client";
  xauth_identity = secret "conpeek-dev" "xauth_identity";

  ikelifetime    = secret "conpeek-dev" "ikelifetime";
  lifetime       = secret "conpeek-dev" "lifetime";

  dpddelay       = "30s";
  dpdtimeout     = "90s";
  dpdaction      = "restart";
  modeconfig     = "pull";

  auto           = "add";
}
