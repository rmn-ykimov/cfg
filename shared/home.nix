# Home Manager base for every host (added by flake.nix): who the user is
# and where the home folder is. Programs and settings live in the topic
# files listed in flake.nix; each host's home.nix adds its own.
{
  lib,
  pkgs,
  username,
  ...
}:
{
  home.username = username;
  home.homeDirectory = lib.mkForce (
    if pkgs.stdenv.hostPlatform.isDarwin then
      "/Users/${username}"
    else
      "/home/${username}"
  );
  home.packages = import ./packages.nix { inherit pkgs; };
  # Tools installed outside Nix put their launchers here (Hermes CLI).
  home.sessionPath = [ "$HOME/.local/bin" ];
}
