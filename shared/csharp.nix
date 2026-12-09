# C#: the .NET SDK on the Linux hosts. The Mac gets its SDK from
# Homebrew (mac/default.nix): the godot-mono cask depends on the
# dotnet-sdk cask and Godot looks for it in /usr/local/share/dotnet, so
# a second SDK from Nix there would only shadow it in the terminal.
{
  packages =
    pkgs:
    pkgs.lib.optionals pkgs.stdenv.hostPlatform.isLinux [
      pkgs.dotnetCorePackages.sdk_9_0-bin
    ];
}
