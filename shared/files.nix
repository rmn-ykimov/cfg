# Files on every host: finding, listing and packing them.
{
  packages = pkgs: [
    pkgs.tree
    pkgs.fd
    pkgs.ripgrep
    pkgs.unzip
    pkgs.zip
    pkgs.rar
  ];
}
