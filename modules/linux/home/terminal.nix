{ host, pkgs, ... }:
{
  imports = [ ../../terminal.nix ];

  programs.git = {
    enable = true;
    settings = {
      user.name = host.name;
      user.email = host.email;
    };
  };

  home.packages = with pkgs; [
    ghostty

    wl-clipboard
  ];

  xdg.configFile."ghostty/config.ghostty".text = ''
    confirm-close-surface = false
    keybind = ctrl+backspace=text:\x17
    clipboard-write = allow
    clipboard-read = allow
  '';
}
