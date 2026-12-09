# Language, date and clock settings for every host, in one place: edit
# the values below. flake.nix adds `nixos` to the NixOS hosts, `darwin`
# to the Mac and `home` to Home Manager on all hosts. Time zones stay in
# the host files (they belong to where the machine is).
let
  # Linux dates and times: day before month, 24-hour clock; the rest of
  # the locale stays en_US. Also used by terminal tools on the Mac.
  timeLocale = "en_GB.UTF-8";
  # Mac region: the menu bar clock ignores date formats and orders day
  # and month by region.
  macRegion = "en_GB";
  # Short and medium dates in Finder and Mac apps (ICU pattern).
  macDate = "d MMM y";
  # ls -l and git log (strftime pattern): "9 Dec 2026 10:37".
  shellDate = "%-d %b %Y %H:%M";
  clock24h = true;
in
{
  nixos = {
    i18n.extraLocaleSettings.LC_TIME = timeLocale;
  };

  darwin = {
    system.defaults = {
      NSGlobalDomain.AppleICUForce24HourTime = clock24h;
      menuExtraClock.Show24Hour = clock24h;
      CustomUserPreferences.NSGlobalDomain = {
        AppleICUDateFormatStrings = {
          "1" = macDate;
          "2" = macDate;
        };
        AppleLocale = macRegion;
      };
    };
  };

  home =
    {
      lib,
      pkgs,
      osConfig,
      ...
    }:
    {
      home.sessionVariables = {
        # GNU ls; the Mac's BSD ls ignores it.
        TIME_STYLE = "+" + shellDate;
        # Linux hosts set LC_TIME system-wide.
        LC_TIME = lib.mkIf pkgs.stdenv.hostPlatform.isDarwin timeLocale;
      };
      programs.git.settings.log.date = "format-local:" + shellDate;
      # Clock in the GNOME top bar (the desktop host).
      dconf.settings."org/gnome/desktop/interface" =
        lib.mkIf (osConfig.services.desktopManager.gnome.enable or false)
          { clock-format = if clock24h then "24h" else "12h"; };
    };
}
