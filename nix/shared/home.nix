# Home Manager settings for every host (added by flake.nix); each host's
# home.nix adds its own.
{
  config,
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
  home.sessionVariables.EDITOR = "nvim";
  # git with LFS (date format: nix/shared/locale.nix)
  programs.git = {
    enable = true;
    lfs.enable = true;
  };
  # Tools installed outside Nix put their launchers here (Hermes CLI).
  home.sessionPath = [ "$HOME/.local/bin" ];

  # ~/.config/nvim points at the live folder in the repo (expects it at ~/cfg),
  # so nvim config edits apply without a rebuild.
  xdg.configFile."nvim".source = config.lib.file.mkOutOfStoreSymlink (
    config.home.homeDirectory + "/cfg/.config/nvim"
  );

  # ruff (Python formatter and linter): 79 columns as in PEP 8 for files
  # outside a project; a project's own pyproject.toml or ruff.toml wins.
  xdg.configFile."ruff/ruff.toml".text = ''
    line-length = 79
  '';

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
