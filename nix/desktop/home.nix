{
  home.stateVersion = "25.05";

  # 24-hour clock in the GNOME top bar.
  dconf.settings."org/gnome/desktop/interface".clock-format = "24h";

  # Rex server reachable from the phone and other devices on the tailnet
  # (its own Tailscale node, sign-in link in `rex server status`).
  services.rex.tailscale = {
    enable = true;
    hostname = "rex-desktop";
  };
}
