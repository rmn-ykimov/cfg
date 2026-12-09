# System tools on every host: the process monitor and the Rust
# implementations of the core utilities.
{
  packages = pkgs: [
    pkgs.htop
    pkgs.uutils-coreutils
    pkgs.uutils-diffutils
    #pkgs.uutils-findutils
  ];
}
