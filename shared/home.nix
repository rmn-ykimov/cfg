# Home Manager settings for every host (added by flake.nix); each host's
# home.nix adds its own.
{
  inputs,
  lib,
  pkgs,
  username,
  ...
}:
{
  imports = [
    inputs.nix-index-database.homeModules.nix-index
    ./programs/zsh.nix
    ./programs/starship.nix
    ./programs/broot.nix
    ./programs/zoxide.nix
    ./programs/rex.nix
  ];

  home.username = username;
  home.homeDirectory = lib.mkForce (
    if pkgs.stdenv.hostPlatform.isDarwin then
      "/Users/${username}"
    else
      "/home/${username}"
  );
  home.packages = import ./packages.nix { inherit pkgs; };
  # git with LFS (date format: shared/locale.nix)
  programs.git = {
    enable = true;
    lfs.enable = true;
  };
  # Tools installed outside Nix put their launchers here (Hermes CLI).
  home.sessionPath = [ "$HOME/.local/bin" ];

  programs = {
    fzf.enable = true;
    # Per-folder environments from .envrc and flakes
    direnv.enable = true;
    direnv.nix-direnv.enable = true;
    # `command-not-found` hints and `, program` to run a program once
    nix-index.enable = true;
    nix-index-database.comma.enable = true;
  };
}
