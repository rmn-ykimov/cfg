# C# for every host, in one place: the .NET SDK.
# flake.nix adds `home` to Home Manager on all hosts.
{
  home =
    { pkgs, ... }:
    {
      home.packages = [ pkgs.dotnetCorePackages.sdk_9_0-bin ];
    };
}
