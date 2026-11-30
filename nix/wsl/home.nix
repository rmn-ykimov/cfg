{ username, ... }:
{
  home = {
    stateVersion = "26.05";
    sessionVariables.SHELL = "/etc/profiles/per-user/${username}/bin/zsh";
  };

  programs = {
    # Claude token for Hermes, Hindsight and gbrain (mode-600 file, not in
    # git).
    zsh.envExtra = ''
      if [ -r "$HOME/.config/claude/oauth-token.env" ]; then
        set -a; . "$HOME/.config/claude/oauth-token.env"; set +a
      fi
    '';
  };
}
