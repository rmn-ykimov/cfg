# Build tools for every host: the C compiler and the build systems that
# projects, Neovim plugins and language packages call.
{
  packages = pkgs: [
    pkgs.gcc
    pkgs.gnumake
    pkgs.cmake
    pkgs.scons
    pkgs.pkg-config
  ];
}
