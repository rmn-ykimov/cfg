# Lua for every host (the Neovim config is written in it).
{
  packages = pkgs: [
    pkgs.luajit
    pkgs.luajitPackages.luarocks
    pkgs.stylua # formatter
    pkgs.lua-language-server
  ];
}
