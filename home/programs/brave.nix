{ lib, pkgs, ... }:

{
  programs.brave = {
    defaultBrowser = lib.mkDefault true;
  
    extensions = lib.mkDefault [
      { id = "nngceckbapebfimnlniiiahkandclblb"; }  # Bitwarden
      { id = "djflhoibgkdhkhhcedjiklpkjnoahfmg"; }  # User-Agent Switcher
      { id = "hkkdnbjbdnfjmnldiogaepcokpldimao"; }  # CMS Detect
      { id = "jocbgkoackihphodedlefohapackjmna"; }  # Measure It
      { id = "ndpmhjnlfkgfalaieeneneenijondgag"; }  # YouTube Anti Translate
      { id = "mnjggcdmjocbbbhaepdhchncahnbgone"; }  # SponsorBlock
      { id = "eimadpbcbfnmbkopoojfekhnkhdbieeh"; }  # Dark Reader
      { id = "bfbameneiokkgbdmiekhjnmfkcnldhhm"; }  # Web Developer
      { id = "bhlhnicpbhignbdhedgjhgdocnmhomnp"; }  # ColorZilla
      { id = "dhdgffkkebhmkfjojejmpbldmpobfkfo"; }  # Tempermonkey
      { id = "gebbhagfogifgggkldgodflihgfeippi"; }  # Return YouTube Dislikes
      { id = "igdgdlihohidgldoodpoljhbhgmdpbol"; }  # History Blocklist
      { id = "lpcaedmchfhocbbapmcbpinfpgnhiddi"; }  # Google Keep
      { id = "pkehgijcmpdhfbdbbnkijodmdjhbjlgp"; }  # uBlock Origin
    ];     
  };
}
