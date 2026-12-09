# Markdown for every host, in one place: the linter.
# flake.nix adds `home` to Home Manager on all hosts.
{
  home =
    { pkgs, ... }:
    {
      home.packages = [ pkgs.markdownlint-cli ];
    };
}
