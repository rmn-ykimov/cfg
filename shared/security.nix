# Security tools on every host.
{
  packages = pkgs: [
    # file encryption for backups (public-key and passphrase modes)
    pkgs.age
    #pkgs.gopass
  ];
}
