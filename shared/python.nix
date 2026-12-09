# Python for every host, in one place: the interpreter, uv for project
# environments, the ruff formatter and linter, and the pyright language
# server. flake.nix adds `home` to Home Manager on all hosts.
{
  home =
    { pkgs, ... }:
    {
      home.packages = [
        pkgs.python314
        pkgs.uv
        pkgs.ruff
        pkgs.pyright
      ];

      # ruff: 79 columns as in PEP 8 for files outside a project; a
      # project's own pyproject.toml or ruff.toml wins.
      xdg.configFile."ruff/ruff.toml".text = ''
        line-length = 79
      '';
    };
}
