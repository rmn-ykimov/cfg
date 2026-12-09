# Containers for every host, in one place: docker compose on all hosts
# and the Docker daemon on the wsl host. flake.nix adds `nixos` to the
# NixOS hosts and `home` to Home Manager on all hosts.
{
  # Docker for projects that bring their stack up with docker compose and
  # for Testcontainers. Rootless: the daemon runs as the user, so no
  # `docker` group (that group is root-equivalent); DOCKER_HOST points at
  # the user's socket. Host ports below 1024 cannot be bound this way.
  nixos =
    { config, lib, ... }:
    lib.mkIf (config.networking.hostName == "wsl") {
      virtualisation.docker.rootless = {
        enable = true;
        setSocketVariable = true;
      };
    };

  home =
    { pkgs, ... }:
    {
      home.packages = [ pkgs.docker-compose ];
    };
}
