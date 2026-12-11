{ secret }:

{
  keyexchange  = secret "conpeek-prod" "keyexchange";

  ike          = secret "conpeek-prod" "ike";
  esp          = secret "conpeek-prod" "esp";

  right        = secret "conpeek-prod" "right";
  rightid      = secret "conpeek-prod" "rightid";
  rightsubnet  = secret "conpeek-prod" "rightsubnet";
  rightauth    = "psk";

  left         = "%defaultroute";
  leftsourceip = "%config";
  leftauth     = "eap-mschapv2";
  eap_identity = secret "conpeek-prod" "eap_identity";

  ikelifetime  = secret "conpeek-prod" "ikelifetime";
  lifetime     = secret "conpeek-prod" "lifetime";

  dpddelay     = "30s";
  dpdaction    = "clear";

  auto         = "add";
}
