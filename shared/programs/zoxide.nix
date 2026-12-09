# zoxide on every host: `cd` that remembers folders and jumps to them by
# part of the name.
{
  home.programs.zoxide = {
    enable = true;
    enableZshIntegration = true;
    options = [ "--cmd cd" ];
  };
}
