{ pkgs, username, ... }:
{
  imports = [ ./hardware-configuration.nix ];

  boot.loader.grub = {
    enable = true;
    device = "/dev/sda";
    useOSProber = true;
  };

  networking.networkmanager.enable = true;
  time.timeZone = "Europe/Podgorica";
  # Dates as "9 Dec 2026", 24-hour clock; the rest stays en_US.
  i18n.extraLocaleSettings.LC_TIME = "en_GB.UTF-8";

  # GNOME on X11, US keyboard
  services.xserver.enable = true;
  services.xserver.xkb.layout = "us";
  services.displayManager.gdm.enable = true;
  services.desktopManager.gnome.enable = true;

  services.printing.enable = true;

  # Sound through PipeWire
  services.pulseaudio.enable = false;
  security.rtkit.enable = true;
  services.pipewire = {
    enable = true;
    alsa.enable = true;
    alsa.support32Bit = true;
    pulse.enable = true;
  };

  users.users.${username} = {
    description = "Roman";
    extraGroups = [ "networkmanager" ];
  };

  programs.firefox.enable = true;

  environment.systemPackages = with pkgs; [
    obsidian
  ];

  # Release of the first install; do not change.
  system.stateVersion = "25.05";
}
