# Rex, the terminal multiplexer: the rex command and its terminfo entry on
# every host; the personal server only on Linux (on macOS the Rex app runs
# it, and the option fails the build there).
{
  inputs,
  lib,
  osConfig,
  pkgs,
  ...
}:
{
  imports = [ inputs.rex.homeManagerModules.default ];

  programs.rex = {
    enable = true;
    # The ssh guard needs Home Manager to own ~/.ssh/config, which is kept
    # by hand here; `rex terminfo setup` adds the guard to it once instead.
    sshGuard = false;
  };

  # Runs as a systemd user service; it outlives logins only with linger.
  # Its own Tailscale node makes it reachable from the phone and other
  # devices on the tailnet as rex-<host> (sign-in link in
  # `rex server status`).
  services.rex = lib.mkIf pkgs.stdenv.hostPlatform.isLinux {
    enable = true;
    tailscale = {
      enable = true;
      hostname = "rex-${osConfig.networking.hostName}";
    };
  };
}
