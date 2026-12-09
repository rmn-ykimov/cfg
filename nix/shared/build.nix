# Build tools for every host, in one place: the C compiler and the build
# systems that projects, Neovim plugins and language packages call.
# flake.nix adds `home` to Home Manager on all hosts.
{
  home =
    { pkgs, ... }:
    {
      home.packages = [
        pkgs.gcc
        pkgs.gnumake
        pkgs.cmake
        pkgs.scons
        pkgs.pkg-config
      ];
    };
}
