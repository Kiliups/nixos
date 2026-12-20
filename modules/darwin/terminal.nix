{ pkgs, ... }:
{
  imports = [ ../terminal.nix ];

  home.packages = [ pkgs.ghostty-bin ];

  xdg.configFile."ghostty/config.ghostty".text = ''
    macos-option-as-alt = false
  '';
}
