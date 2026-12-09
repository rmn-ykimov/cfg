# Lua for every host, in one place (the Neovim config is written in it).
# flake.nix adds `home` to Home Manager on all hosts.
{
  home =
    { pkgs, ... }:
    {
      home.packages = [
        pkgs.luajit
        pkgs.luajitPackages.luarocks
        pkgs.stylua # formatter
        pkgs.lua-language-server
      ];
    };
}
