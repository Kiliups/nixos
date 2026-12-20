{ pkgs, ... }:
{
  home.sessionVariables.TERMINAL = "ghostty";

  programs.zsh.initContent = ''
    eval "$(wt config shell init zsh)"
  '';

  home.packages = [ pkgs.worktrunk ];

  xdg.configFile."ghostty/config.ghostty".text = ''
    font-family = "JetBrains Mono"
    theme = "Catppuccin Macchiato"
    shell-integration-features = ssh-env,ssh-terminfo
  '';

  xdg.configFile."worktrunk/config.toml".text = ''
    worktree-path = "{{ repo_path }}/../tree/{{ repo }}-{{ branch | sanitize }}"

    [remove]
    delete-branch = false
  '';
}
