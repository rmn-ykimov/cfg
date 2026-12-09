{ pkgs, ... }:
# Packages installed on every host (one nixpkgs, nixos-unstable).
with pkgs;
[
  # System Tools
  ## File Management
  tree
  unzip
  rar
  zip
  fd
  ripgrep

  ## System Monitoring
  htop
  uutils-coreutils
  #uutils-findutils
  uutils-diffutils

  ## Network Tools
  curl
  wget
  inetutils

  ## Encryption
  # file encryption for backups (public-key and passphrase modes)
  age

  # Shell and Terminal
  # (zsh, starship, zoxide and broot come from nix/shared/programs/)

  ## Terminal Multiplexer
  tmux

  ## Shell Utilities
  tldr

  ## Shells
  #nushell

  #gopass

  ffmpeg
  postgresql
  docker-compose
  # djvu2pdf was removed from nixpkgs (unmaintained); `ddjvu -format=pdf`
  # does the same
  djvulibre
  #blender

  pkg-config
  imagemagick

  # Development

  ## Editors and IDEs
  neovim
  #vscode

  ## Version Control
  # (git and git-lfs come from programs.git in nix/shared/home.nix)

  ## Languages and Compilers
  gcc

  markdownlint-cli

  ### Python
  # (interpreter, uv, ruff and pyright: nix/shared/python.nix)

  ### Lua
  luajit
  luajitPackages.luarocks
  stylua
  lua-language-server

  ### Zig
  zig

  ### NodeJS
  nodejs_24

  ### TypeScript and JavaScript
  vtsls # language server; uses the project's own TypeScript when present
  vscode-langservers-extracted # ESLint language server
  # Formatter for code outside projects that pin their own (a project's
  # node_modules/.bin/prettier and its config win, see conform.lua)
  prettier

  ### Java
  # (JDK, Maven, language servers and formatter: nix/shared/java.nix)

  ### Rust
  rustc
  cargo

  ### Nix
  nixfmt
  nixd

  ## Development Tools
  tree-sitter
  scons
  cmake
  gnumake
  dotnetCorePackages.sdk_9_0-bin
  #claude-code

  #anki-bin
  #zoom-us
  #dbeaver-bin
  #minikube
]
