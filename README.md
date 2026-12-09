# cfg

Nix configuration for three hosts in one flake: macOS (nix-darwin), a NixOS
desktop and NixOS-WSL, plus a Neovim configuration based on kickstart.nvim.

## Layout

```text
flake.nix            inputs and the three hosts: wsl, desktop, mac
flake.lock           one lock for all hosts
.config/nvim/        Neovim config (lazy.nvim, one file per plugin)
shared/              the same on every host
  home.nix           Home Manager base: user name and home folder
  files.nix          tree, fd, ripgrep, zip, unzip, rar
  system.nix         htop, uutils core utilities
  network.nix        curl, wget, inetutils
  security.nix       age
  media.nix          ffmpeg, ImageMagick, DjVu tools
  locale.nix         language, date and clock settings for every host
  editor.nix         Neovim, tree-sitter CLI, EDITOR, link to .config/nvim
  nix.nix            Nix settings; nixfmt and the nixd language server
  java.nix           JDK, Maven, Java tooling for Neovim
  python.nix         Python, uv, ruff, pyright
  node.nix           Node, TypeScript and ESLint servers, prettier
  lua.nix            LuaJIT, luarocks, stylua, the Lua language server
  rust.nix           rustc, cargo
  zig.nix            Zig
  csharp.nix         .NET SDK on Linux (the Mac has Homebrew's, for Godot)
  markdown.nix       markdownlint
  build.nix          gcc, make, cmake, scons, pkg-config
  databases.nix      PostgreSQL client; the server on the wsl host
  containers.nix     docker compose; the Docker daemon on the wsl host
  zsh.nix            zsh: login shell on Linux, aliases, highlighting
  starship.nix       the prompt
  shell-tools.nix    fzf, direnv, nix-index, tldr
  zoxide.nix         cd that remembers folders
  broot.nix          folder tree navigator
  git.nix            git with LFS
  rex.nix            Rex terminal multiplexer; keep-awake agent on the Mac
<host>/              one folder per host, named like the flake output
  default.nix        the system
  home.nix           Home Manager additions for this host
wsl/                 NixOS-WSL
  certs.nix          extra root CA for system, Node, Python and the JDK
  nix-ld.nix         libraries for prebuilt Linux binaries
desktop/             NixOS desktop (GNOME)
mac/                 macOS (nix-darwin + nix-homebrew)
```

## How a host is put together

```mermaid
flowchart LR
    flake["flake.nix<br/>inputs, one flake.lock"]

    subgraph shared["shared/: the same on every host"]
        home["home.nix<br/>user name, home folder"]
        subgraph topics["topics: one file each, system and home parts"]
            shell["zsh.nix, starship.nix, shell-tools.nix"]
            shell2["zoxide.nix, broot.nix, git.nix, rex.nix"]
            tools["files.nix, system.nix, network.nix"]
            tools2["security.nix, media.nix"]
            settings["locale.nix, nix.nix, editor.nix"]
            langs["java.nix, python.nix, node.nix"]
            langs2["lua.nix, rust.nix, zig.nix"]
            langs3["csharp.nix, markdown.nix"]
            build["build.nix"]
            services["databases.nix, containers.nix"]
        end
    end

    subgraph hosts["&lt;host&gt;/: what only this machine needs"]
        wsl["wsl<br/>NixOS-WSL"]
        desktop["desktop<br/>NixOS, GNOME"]
        mac["mac<br/>nix-darwin, Homebrew"]
    end

    nvim[".config/nvim<br/>live folder in the repo"]

    flake --> shared
    settings -. "link ~/.config/nvim" .-> nvim
    shared --> wsl
    shared --> desktop
    shared --> mac
    wsl --> owsl["nixosConfigurations.wsl"]
    desktop --> odesktop["nixosConfigurations.desktop"]
    mac --> omac["darwinConfigurations.mac"]
```

A topic file returns a `packages` list for every host and, where it needs
them, the modules `nixos`, `darwin` and `home`; `flake.nix` lists the files.

## Apply

```shell
# macOS
darwin-rebuild switch --flake ~/cfg#mac

# NixOS desktop
sudo nixos-rebuild switch --flake ~/cfg#desktop

# NixOS-WSL (reads a root CA kept outside the repo, hence --impure)
sudo nixos-rebuild switch --impure --flake ~/cfg#wsl
```

The WSL host expects the CA at `/etc/nixos/extra-ca/root-ca.pem` (root-owned);
without it the build stops with a message saying so.

## Update

`nix flake update` in `~/cfg` moves every host to the same new versions;
then switch each host. `nix fmt` formats every `.nix` file.

## Check

`nix flake check --impure` evaluates all three hosts on any machine (the
Mac config too, without building it), so a mistake shows up before a push.

## Node 22 shell

`nix develop ~/cfg#node22` in a project folder gives Node 22 with pnpm and
yarn through corepack (Linux hosts); every host has Node 24 by default.

## Neovim

Home Manager links `~/.config/nvim` to `~/cfg/.config/nvim` on switch, so the
repo must live at `~/cfg`; edits to the nvim config apply without a rebuild.

Plugins install on first start. Treesitter parsers are listed in
`lua/plugins/treesitter.lua`; add a language there to get highlighting for it.
