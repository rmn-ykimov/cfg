# Zig for every host, in one place.
# flake.nix adds `home` to Home Manager on all hosts.
{
  home =
    { pkgs, ... }:
    {
      home.packages = [ pkgs.zig ];
    };
}
