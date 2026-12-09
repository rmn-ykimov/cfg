# Rust for every host, in one place: the compiler and cargo.
# flake.nix adds `home` to Home Manager on all hosts.
{
  home =
    { pkgs, ... }:
    {
      home.packages = [
        pkgs.rustc
        pkgs.cargo
      ];
    };
}
