{
  home.stateVersion = "26.05";

  # Claude token for Hermes, Hindsight and gbrain (mode-600 file, not in
  # git).
  programs.zsh.envExtra = ''
    if [ -r "$HOME/.config/claude/oauth-token.env" ]; then
      set -a; . "$HOME/.config/claude/oauth-token.env"; set +a
    fi
  '';
}
