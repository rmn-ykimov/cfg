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
        ./shared/locale.nix
        ./shared/programs/zsh.nix
        ./shared/programs/starship.nix
        ./shared/programs/shell-tools.nix
        ./shared/programs/zoxide.nix
        ./shared/programs/broot.nix
        ./shared/programs/git.nix
        ./shared/programs/rex.nix
        ./shared/files.nix
        ./shared/system.nix
        ./shared/network.nix
        ./shared/security.nix
        ./shared/media.nix
        ./shared/editor.nix
        ./shared/java.nix
        ./shared/python.nix
        ./shared/node.nix
        ./shared/lua.nix
        ./shared/rust.nix
        ./shared/zig.nix
        ./shared/csharp.nix
        ./shared/markdown.nix
        ./shared/build.nix
        ./shared/databases.nix
        ./shared/containers.nix
        ./shared/nix.nix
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

      # Modules of one host: `extra` first, then its folder <name>/ with
      # default.nix (the system) and home.nix (Home Manager, on top of
      # shared/home.nix).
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
                ./shared/home.nix
              ]
              ++ part "home"
              ++ topicPackages;
              users.${username} = import ./${name}/home.nix;
            };
          }
        ]
        ++ extra
        ++ [ ./${name} ];

      # NixOS hosts also share the host name (the flake output name) and
      # the user account (its shell: shared/programs/zsh.nix).
      nixos =
        name: extra:
        nixpkgs.lib.nixosSystem {
          inherit specialArgs;
          modules = host name (
            [
              home-manager.nixosModules.home-manager
              {
                networking.hostName = name;
                users.users.${username} = {
                  isNormalUser = true;
                  extraGroups = [ "wheel" ];
                };
              }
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

      # `nix flake check --impure` evaluates every host: the NixOS hosts
      # are checked by Nix itself (wsl reads a file outside the repo, hence
      # --impure); this adds the Mac, which Nix does not check, so a
      # mistake in its config shows up on any machine before a push.
      # Evaluation only, nothing of the Mac is built.
      checks = nixpkgs.lib.genAttrs [ "x86_64-linux" "aarch64-darwin" ] (
        system:
        let
          mac = self.darwinConfigurations.mac.system.drvPath;
        in
        {
          mac = nixpkgs.legacyPackages.${system}.writeText "mac-evaluates" (
            builtins.unsafeDiscardStringContext mac
          );
        }
      );

      # Node 22 for projects pinned to it (shared/node.nix has Node 24):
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
