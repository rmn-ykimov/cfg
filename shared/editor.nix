# Neovim for every host, in one place: the editor, the tree-sitter CLI
# its parsers are built with, EDITOR, and the link to the config folder.
# flake.nix adds `home` to Home Manager on all hosts. Language servers
# and formatters live in the file of their language.
{
  home =
    { config, pkgs, ... }:
    {
      home.packages = [
        pkgs.neovim
        pkgs.tree-sitter # nvim-treesitter builds parsers with it
        #pkgs.vscode
      ];
      home.sessionVariables.EDITOR = "nvim";

      # ~/.config/nvim points at the live folder in the repo (expects it
      # at ~/cfg), so nvim config edits apply without a rebuild.
      xdg.configFile."nvim".source = config.lib.file.mkOutOfStoreSymlink (
        config.home.homeDirectory + "/cfg/.config/nvim"
      );
    };
}
