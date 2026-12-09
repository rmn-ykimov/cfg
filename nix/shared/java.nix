# Java for every host, in one place: the JDK and Maven, the Java and XML
# language servers, the formatter, and the files nvim-jdtls needs.
# flake.nix adds `nixos` to the NixOS hosts and `home` to Home Manager.
# The extra root CA for this JDK is added in nix/wsl/certs.nix, which
# reads `jdk` from here.
let
  # JDK for projects, Maven and JAVA_HOME (projects keep their own
  # release level in pom.xml).
  jdk = "temurin-bin-25";
  # JDK the language server and google-java-format run on (one JDK for
  # both instead of a separate ~0.9 GB JDK 21).
  toolsJdk = "jdk25";
  # Test extension for nvim-jdtls; must match the jdtls version: its
  # plugin pins the ASM bundle jdtls ships (0.45.0 in nixpkgs wants ASM
  # 9.9 and does not load in jdtls 1.63, which has ASM 9.10). Recheck
  # this pair after `nix flake update` moves jdtls.
  javaTest = {
    version = "0.47.0";
    hash = "sha256-UL9sCPstd857xs8KTckpkLPR+UkA1GvjIhE9HFtAJ0s=";
  };
in
{
  inherit jdk;

  # The WSL host runs the Selenium suites: JAVA_HOME for them and Chrome
  # (WebDriverManager downloads chromedriver for it; it runs via
  # nix-ld). The Mac gets Chrome from Homebrew.
  nixos =
    {
      config,
      lib,
      pkgs,
      ...
    }:
    lib.mkIf (config.networking.hostName == "wsl") {
      environment.systemPackages = [ pkgs.google-chrome ];
      environment.variables.JAVA_HOME = "${pkgs.${jdk}}";
    };

  home =
    { pkgs, ... }:
    {
      home.packages = [
        pkgs.${jdk}
        (pkgs.maven.override { jdk_headless = pkgs.${jdk}; })
        pkgs.jdt-language-server
        pkgs.lemminx # XML language server (pom.xml, testng.xml)
        (pkgs.google-java-format.override { jre = pkgs.${toolsJdk}; })
      ];

      # Java debug and test extensions and the Lombok agent for
      # nvim-jdtls (see .config/nvim/lua/plugins/jdtls.lua), at fixed
      # paths.
      xdg.dataFile =
        let
          market = pkgs.vscode-utils.extensionFromVscodeMarketplace;
          vscjava = pkgs.vscode-extensions.vscjava // {
            vscode-java-test = market {
              publisher = "vscjava";
              name = "vscode-java-test";
              inherit (javaTest) version hash;
            };
          };
          server = name: "share/vscode/extensions/vscjava.${name}/server";
          ext = name: "${vscjava.${name}}/${server name}";
          lombok = "${pkgs.lombok}/share/java/lombok.jar";
        in
        {
          "nvim/jdtls/java-debug".source = ext "vscode-java-debug";
          "nvim/jdtls/java-test".source = ext "vscode-java-test";
          "nvim/jdtls/lombok.jar".source = lombok;
        };
    };
}
