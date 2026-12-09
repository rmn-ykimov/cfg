{
  description = "nix-darwin, NixOS and NixOS-WSL hosts";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";
    home-manager.url = "github:nix-community/home-manager/master";
    home-manager.inputs.nixpkgs.follows = "nixpkgs";

    # macOS
    nix-darwin.url = "github:nix-darwin/nix-darwin/master";
    nix-darwin.inputs.nixpkgs.follows = "nixpkgs";
    nix-homebrew.url = "github:zhaofengli/nix-homebrew";

    # Prebuilt nix-index database (command-not-found, comma)
    nix-index-database.url = "github:nix-community/nix-index-database";
    nix-index-database.inputs.nixpkgs.follows = "nixpkgs";

    # Rex, the terminal multiplexer (prebuilt release, stable channel);
    # `nix flake update rex` moves to the newest release.
    rex.url = "https://pkgs.superlogical.com/rex/nix/stable.tar.gz";
    rex.inputs.nixpkgs.follows = "nixpkgs";

    # WSL
    nixos-wsl.url = "github:nix-community/NixOS-WSL";
    nixos-wsl.inputs.nixpkgs.follows = "nixpkgs";
  };

  outputs =
    inputs@{
      self,
      nixpkgs,
      home-manager,
      nix-darwin,
      nix-homebrew,
      nixos-wsl,
      ...
    }:
    let
      username = "roman";
      specialArgs = { inherit inputs self username; };

      # Topics kept in one file each, for every host. A topic file returns
      # up to four parts: `packages` (a list built from pkgs, installed
      # through Home Manager on all hosts) and the modules `nixos` (NixOS
      # hosts), `darwin` (the Mac) and `home` (Home Manager on all hosts).
      topics = map import [
        ./nix/shared/locale.nix
        ./nix/shared/java.nix
        ./nix/shared/python.nix
        ./nix/shared/node.nix
        ./nix/shared/lua.nix
        ./nix/shared/rust.nix
        ./nix/shared/zig.nix
        ./nix/shared/csharp.nix
        ./nix/shared/markdown.nix
        ./nix/shared/build.nix
        ./nix/shared/databases.nix
        ./nix/shared/containers.nix
        ./nix/shared/nix.nix
      ];
      # `part` collects the modules of one kind; `topicPackages` turns
      # each `packages` list into a Home Manager module.
      part = kind: map (t: t.${kind} or { }) topics;
      topicPackages = map (
        t:
        { pkgs, ... }:
        {
          home.packages = t.packages pkgs;
        }
      ) (builtins.filter (t: t ? packages) topics);

      # Modules of one host: `extra` first, then its folder nix/<name>/ with
      # default.nix (the system) and home.nix (Home Manager, on top of
      # nix/shared/home.nix).
      host =
        name: extra:
        [
          {
            home-manager = {
              useGlobalPkgs = true;
              useUserPackages = true;
              backupFileExtension = "hm-backup";
              extraSpecialArgs = specialArgs;
              sharedModules = [
                ./nix/shared/home.nix
              ]
              ++ part "home"
              ++ topicPackages;
              users.${username} = import ./nix/${name}/home.nix;
            };
          }
        ]
        ++ extra
        ++ [ ./nix/${name} ];

      # NixOS hosts also share the host name (the flake output name) and
      # the user account with zsh as its shell.
      nixos =
        name: extra:
        nixpkgs.lib.nixosSystem {
          inherit specialArgs;
          modules = host name (
            [
              home-manager.nixosModules.home-manager
              (
                { pkgs, ... }:
                {
                  networking.hostName = name;
                  programs.zsh.enable = true;
                  # zsh completion for system packages; zsh as a login shell
                  environment.pathsToLink = [ "/share/zsh" ];
                  environment.shells = [ pkgs.zsh ];
                  users.users.${username} = {
                    isNormalUser = true;
                    extraGroups = [ "wheel" ];
                    shell = pkgs.zsh;
                  };
                }
              )
            ]
            ++ part "nixos"
            ++ extra
          );
        };
    in
    {
      # `nix fmt` formats every .nix file in the repo with nixfmt, 79 columns
      formatter = nixpkgs.lib.genAttrs [ "x86_64-linux" "aarch64-darwin" ] (
        system:
        nixpkgs.legacyPackages.${system}.nixfmt-tree.override {
          settings.formatter.nixfmt.options = [ "--width=79" ];
        }
      );

      # Node 22 for projects pinned to it (nix/shared/node.nix has Node 24):
      # `nix develop ~/cfg#node22` in the project folder. pnpm/yarn come
      # through corepack in the version the project's package.json names.
      devShells.x86_64-linux.node22 =
        let
          pkgs = nixpkgs.legacyPackages.x86_64-linux;
          corepackTool =
            name: pkgs.writeShellScriptBin name ''exec corepack ${name} "$@"'';
        in
        pkgs.mkShell {
          packages = [
            pkgs.nodejs_22
            (corepackTool "pnpm")
            (corepackTool "yarn")
          ];
          COREPACK_ENABLE_DOWNLOAD_PROMPT = "0";
        };

      # sudo nixos-rebuild switch --impure --flake ~/cfg#wsl
      nixosConfigurations.wsl = nixos "wsl" [ nixos-wsl.nixosModules.wsl ];

      # sudo nixos-rebuild switch --flake ~/cfg#desktop
      nixosConfigurations.desktop = nixos "desktop" [ ];

      # darwin-rebuild switch --flake ~/cfg#mac
      darwinConfigurations.mac = nix-darwin.lib.darwinSystem {
        inherit specialArgs;
        modules = host "mac" (
          [
            home-manager.darwinModules.home-manager
            nix-homebrew.darwinModules.nix-homebrew
          ]
          ++ part "darwin"
        );
      };
    };
}
