# Rex, the terminal multiplexer, for every host in one place. flake.nix
# adds `home` to Home Manager on all hosts (the rex command and its
# terminfo entry; the personal server only on Linux, since on macOS the
# Rex app runs it and the option fails the build there) and `darwin` to
# the Mac. Remote access through Tailscale is set in the host that has it
# (desktop/home.nix).
{
  home =
    { inputs, pkgs, ... }:
    {
      imports = [ inputs.rex.homeManagerModules.default ];

      programs.rex = {
        enable = true;
        # The ssh guard needs Home Manager to own ~/.ssh/config, which is
        # kept by hand here; `rex terminfo setup` adds the guard to it
        # once instead.
        sshGuard = false;
      };

      # Runs as a systemd user service; it outlives logins only with
      # linger.
      services.rex.enable = pkgs.stdenv.hostPlatform.isLinux;
    };

  darwin = {
    # Keep the machine up so rex sessions stay reachable from the
    # sandbox; the display may still sleep.
    launchd.agents.caffeinate-rex = {
      command = "/usr/bin/caffeinate -ims";
      serviceConfig = {
        RunAtLoad = true;
        KeepAlive = true;
      };
    };
  };
}
