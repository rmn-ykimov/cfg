# git with LFS on every host. The date format of git log is set in
# shared/locale.nix.
{
  home.programs.git = {
    enable = true;
    lfs.enable = true;
  };
}
