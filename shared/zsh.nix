# zsh for every host, in one place. flake.nix adds `nixos` to the NixOS
# hosts (zsh as the login shell) and `home` to Home Manager on all hosts
# (aliases, suggestions, highlighting). The Mac logs in with the system
# zsh.
#
# Parked: nushell as a second shell (pkgs.nushell in home.packages).
{
  nixos =
    { pkgs, username, ... }:
    {
      programs.zsh.enable = true;
      # zsh completion for system packages; zsh as a login shell
      environment.pathsToLink = [ "/share/zsh" ];
      environment.shells = [ pkgs.zsh ];
      users.users.${username}.shell = pkgs.zsh;
    };

  home =
    {
      lib,
      osConfig,
      username,
      ...
    }:
    {
      programs.zsh = {
        enable = true;
        shellAliases = {
          ll = "ls -lah";
          h = "history";
        };
        autosuggestion.enable = true;
        syntaxHighlighting.enable = true;
        enableCompletion = true;
      };

      # SHELL is set by hand on the wsl host only.
      home.sessionVariables.SHELL = lib.mkIf (
        osConfig.networking.hostName == "wsl"
      ) "/etc/profiles/per-user/${username}/bin/zsh";
    };
}
