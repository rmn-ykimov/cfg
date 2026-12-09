# Node, TypeScript and JavaScript for every host, in one place.
# flake.nix adds `home` to Home Manager on all hosts. Projects pinned to
# Node 22 use the `node22` shell in flake.nix instead.
{
  home =
    { pkgs, ... }:
    {
      home.packages = [
        pkgs.nodejs_24
        # Language server; uses the project's own TypeScript when present.
        pkgs.vtsls
        # ESLint language server
        pkgs.vscode-langservers-extracted
        # Formatter for code outside projects that pin their own (a
        # project's node_modules/.bin/prettier and its config win, see
        # conform.lua).
        pkgs.prettier
      ];
    };
}
