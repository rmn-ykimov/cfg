# Nix for every host, in one place: the settings of Nix itself (NixOS
# and nix-darwin share these options) and the tools for writing Nix
# code. flake.nix adds `nixos` to the NixOS hosts, `darwin` to the Mac
# and `home` to Home Manager on all hosts; `nix fmt` is set up there.
let
  settings = {
    nix.settings = {
      experimental-features = [
        "nix-command"
        "flakes"
      ];
      # Hard-link identical files on every build.
      auto-optimise-store = true;
    };
    nix.gc = {
      automatic = true;
      options = "--delete-older-than 7d";
    };
    nixpkgs.config.allowUnfree = true;
  };
in
{
  nixos = settings;
  darwin = settings;

  home =
    { pkgs, ... }:
    {
      home.packages = [
        pkgs.nixfmt # formatter
        pkgs.nixd # language server
      ];
    };
}
