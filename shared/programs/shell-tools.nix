# Helpers for working in the shell, on every host: the fuzzy finder,
# per-folder environments, hints for commands that are not installed,
# short manuals.
{
  # tldr: a page of examples for a command (`tldr tar`)
  packages = pkgs: [ pkgs.tldr ];

  home =
    { inputs, ... }:
    {
      imports = [ inputs.nix-index-database.homeModules.nix-index ];

      programs = {
        fzf.enable = true;
        # Per-folder environments from .envrc and flakes
        direnv.enable = true;
        direnv.nix-direnv.enable = true;
        # `command-not-found` hints and `, program` to run a program once
        nix-index.enable = true;
        nix-index-database.comma.enable = true;
      };
    };
}
