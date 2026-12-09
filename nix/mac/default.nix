# macOS host: everything specific to nix-darwin.
{
  config,
  pkgs,
  self,
  username,
  ...
}:
{
  nixpkgs.hostPlatform = "aarch64-darwin";
  system.primaryUser = username;

  # Git commit of this config, shown by darwin-version.
  system.configurationRevision = self.rev or self.dirtyRev or null;

  # Release of the first install; read `darwin-rebuild changelog` before
  # changing.
  system.stateVersion = 5;

  system.defaults = {
    dock = {
      autohide = true;
      show-recents = false;
      launchanim = true;
      orientation = "bottom";
      tilesize = 65;
    };
    SoftwareUpdate.AutomaticallyInstallMacOSUpdates = true;
    magicmouse.MouseButtonMode = "OneButton";
    finder = {
      AppleShowAllExtensions = true;
      ShowPathbar = true;
      # list view in new Finder windows
      FXPreferredViewStyle = "Nlsv";
    };
    # 24-hour clock everywhere, menu bar included.
    NSGlobalDomain.AppleICUForce24HourTime = true;
    menuExtraClock.Show24Hour = true;
    # Short and medium dates as "9 Dec 2026" in Finder and apps.
    # Region UK (language stays English US): the menu bar clock ignores
    # the formats above and orders day and month by region.
    CustomUserPreferences.NSGlobalDomain = {
      AppleICUDateFormatStrings = {
        "1" = "d MMM y";
        "2" = "d MMM y";
      };
      AppleLocale = "en_GB";
    };
  };

  # Touch ID for sudo; reattach makes it work inside tmux and Rex.
  security.pam.services.sudo_local = {
    touchIdAuth = true;
    reattach = true;
  };

  networking.applicationFirewall.enableStealthMode = true;

  # No sound at power-on (NVRAM StartupMute).
  system.startup.chime = false;

  # Verify the running firewall, not just the setter exit status.
  system.activationScripts.postActivation.text = ''
    if ! /usr/libexec/ApplicationFirewall/socketfilterfw --getstealthmode | /usr/bin/grep -Fx "Firewall stealth mode is on"; then
      echo "warning: firewall stealth mode did not report on" >&2
    fi
  '';

  # Keep the machine up so rex sessions stay reachable from the sandbox;
  # the display may still sleep.
  launchd.agents.caffeinate-rex = {
    command = "/usr/bin/caffeinate -ims";
    serviceConfig = {
      RunAtLoad = true;
      KeepAlive = true;
    };
  };

  # Apps with a window come from Homebrew; the shared package list comes
  # through Home Manager (nix/shared/home.nix), like on the other hosts.
  nix-homebrew = {
    enable = true;
    enableRosetta = true;
    # User owning the Homebrew prefix
    user = username;
  };
  homebrew = {
    enable = true;
    casks = [
      #"jupyterlab"
      #"vlc"
      "godot-mono"
      # needed by godot-mono; listed so the cleanup does not try to remove it
      "dotnet-sdk"
      #"amneziavpn"
      #"darktable"
      #"gimp"
      "google-chrome"
      "obsidian"
      # Keep the CLI and terminfo in Home Manager.
      {
        name = "rex-app";
        args.no_binaries = true;
      }
      "zotero"
      #"tailscale"
    ];
    onActivation = {
      cleanup = "zap";
      autoUpdate = true;
      upgrade = true;
    };
  };

  # Aliases in /Applications/Nix Apps for Nix packages that ship an .app,
  # so Spotlight finds them; mkalias is here for this script.
  environment.systemPackages = [ pkgs.mkalias ];
  system.activationScripts.applications.text =
    let
      env = pkgs.buildEnv {
        name = "system-applications";
        paths = config.environment.systemPackages;
        pathsToLink = [ "/Applications" ];
      };
    in
    pkgs.lib.mkForce ''
      # Set up applications.
      echo "setting up /Applications..." >&2
      rm -rf /Applications/Nix\ Apps
      mkdir -p /Applications/Nix\ Apps
      find ${env}/Applications -maxdepth 1 -type l -exec readlink '{}' + |
      while read -r src; do
        app_name=$(basename "$src")
        echo "copying $src" >&2
        ${pkgs.mkalias}/bin/mkalias "$src" "/Applications/Nix Apps/$app_name"
      done
    '';
}
