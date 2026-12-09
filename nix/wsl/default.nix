{
  username,
  pkgs,
  ...
}:
{
  imports = [
    ./certs.nix
    ./nix-ld.nix
    ./postgresql.nix
  ];

  nixpkgs.hostPlatform = "x86_64-linux";

  wsl = {
    enable = true;
    defaultUser = username;
    startMenuLaunchers = true;
    wslConf.automount.root = "/mnt";
    wslConf.interop.appendWindowsPath = false;
    wslConf.network.generateHosts = false;
  };

  time.timeZone = "Europe/Budapest";
  # Dates as "9 Dec 2026", 24-hour clock; the rest stays en_US.
  i18n.extraLocaleSettings.LC_TIME = "en_GB.UTF-8";

  # Keeps user services (Hermes gateway, gbrain autopilot, Hindsight
  # backup) running without an open WSL window.
  users.users.${username}.linger = true;

  # sudo asks for the password (set it from Windows:
  # wsl -d NixOS -u root passwd <user>). No trusted-users: that would give
  # root through the Nix daemon and bypass the password.
  security.sudo.wheelNeedsPassword = true;

  # WSL has no console; getty@tty1 fails on every switch since 26.11.
  systemd.services."getty@tty1".enable = false;
  systemd.services."autovt@tty1".enable = false;

  # Local embeddings for gbrain; port 11435 is what ~/.gbrain/serve-mcp.sh
  # uses.
  services.ollama = {
    enable = true;
    host = "127.0.0.1";
    port = 11435;
    loadModels = [ "nomic-embed-text" ];
  };

  # Docker for projects that bring their stack up with docker compose and
  # for Testcontainers. Rootless: the daemon runs as the user, so no
  # `docker` group (that group is root-equivalent); DOCKER_HOST points at
  # the user's socket. Host ports below 1024 cannot be bound this way.
  virtualisation.docker.rootless = {
    enable = true;
    setSocketVariable = true;
  };

  # JDK, Maven and Java tools come from shared/packages.nix. Selenium:
  # WebDriverManager downloads chromedriver for this Chrome; it runs via
  # nix-ld.
  environment.systemPackages = [ pkgs.google-chrome ];
  environment.variables.JAVA_HOME = "${pkgs.temurin-bin-25}";

  # Release of the first install (NixOS-WSL 2605.7.2); do not change.
  system.stateVersion = "26.05";
}
