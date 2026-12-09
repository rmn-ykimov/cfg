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
  home.sessionVariables = {
    EDITOR = "nvim";
    # GNU ls: "9 Dec 2026 10:37"
    TIME_STYLE = "+%-d %b %Y %H:%M";
  };
  # git with LFS; git log and show: "9 Dec 2026 10:37" in local time.
  programs.git = {
    enable = true;
    lfs.enable = true;
    settings.log.date = "format-local:%-d %b %Y %H:%M";
  };
  # Tools installed outside Nix put their launchers here (Hermes CLI).
  home.sessionPath = [ "$HOME/.local/bin" ];

  # ~/.config/nvim points at the live folder in the repo (expects it at ~/cfg),
  # so nvim config edits apply without a rebuild.
  xdg.configFile."nvim".source = config.lib.file.mkOutOfStoreSymlink (
    config.home.homeDirectory + "/cfg/.config/nvim"
  );

  # Java debug and test extensions and the Lombok agent for nvim-jdtls
  # (see .config/nvim/lua/plugins/jdtls.lua), at fixed paths.
  xdg.dataFile =
    let
      vscjava = pkgs.vscode-extensions.vscjava // {
        # The test extension must match the jdtls version: its plugin pins
        # the ASM bundle jdtls ships (0.45.0 in nixpkgs wants ASM 9.9 and
        # does not load in jdtls 1.63, which has ASM 9.10). Recheck this
        # pair after `nix flake update` moves jdtls.
        vscode-java-test = pkgs.vscode-utils.extensionFromVscodeMarketplace {
          publisher = "vscjava";
          name = "vscode-java-test";
          version = "0.47.0";
          hash = "sha256-UL9sCPstd857xs8KTckpkLPR+UkA1GvjIhE9HFtAJ0s=";
        };
      };
      server = name: "share/vscode/extensions/vscjava.${name}/server";
      ext = name: "${vscjava.${name}}/${server name}";
    in
    {
      "nvim/jdtls/java-debug".source = ext "vscode-java-debug";
      "nvim/jdtls/java-test".source = ext "vscode-java-test";
      "nvim/jdtls/lombok.jar".source = "${pkgs.lombok}/share/java/lombok.jar";
    };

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
