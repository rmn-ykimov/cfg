# Network tools on every host: downloads and the classic clients (ftp,
# telnet, ping and others from inetutils).
{
  packages = pkgs: [
    pkgs.curl
    pkgs.wget
    pkgs.inetutils
  ];
}
