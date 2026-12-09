{ lib, ... }:

{
  programs.git = {
    enable = lib.mkDefault true;
    lfs.enable = lib.mkDefault true;

    includes = [
      { path = "/run/secrets/git-identity"; }
    ];

    settings = {
      user.useConfigOnly = true;

      init.defaultBranch = lib.mkDefault "master";
      pull.ff = lib.mkDefault "only";
      push.autoSetupRemote = lib.mkDefault true;
      fetch.prune = lib.mkDefault true;
      merge.conflictStyle = lib.mkDefault "zdiff3";
      rerere.enabled = lib.mkDefault true;
      diff.algorithm = lib.mkDefault "histogram";
      color.ui = lib.mkDefault "auto";
      core.editor = lib.mkDefault "vim";
    };
  };
}
