# Rex, the terminal multiplexer: the rex command and its terminfo entry on
# every host; the personal server only on Linux (on macOS the Rex app runs
# it, and the option fails the build there).
{ inputs, pkgs, ... }:
{
  imports = [ inputs.rex.homeManagerModules.default ];

  programs.rex = {
    enable = true;
    # The ssh guard needs Home Manager to own ~/.ssh/config, which is kept
    # by hand here; `rex terminfo setup` adds the guard to it once instead.
    sshGuard = false;
  };

  # Runs as a systemd user service; it outlives logins only with linger.
  services.rex.enable = pkgs.stdenv.hostPlatform.isLinux;
}
