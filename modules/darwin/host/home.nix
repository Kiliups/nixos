{
  pkgs,
  pkgs-master,
  host,
  ...
}:
{
  imports = [
    ../default.nix
  ];

  targets.darwin.copyApps.enable = false;
  targets.darwin.linkApps.enable = true;

  home = {
    inherit (host) username;
    homeDirectory = "/Users/${host.username}";
    stateVersion = "26.11";
  };

  programs.home-manager.enable = true;
  home.packages = [ pkgs-master.llama-cpp ];

  stylix = {
    enable = true;
    base16Scheme = "${pkgs.base16-schemes}/share/themes/catppuccin-macchiato.yaml";
    overlays.enable = false;
    targets = {
      neovim.enable = false;
      rofi.enable = false;
      vscode.enable = false;
      zed.enable = false;
    };
  };

  development = {
    git.enable = true;
    shell.enable = true;
    herdr.enable = true;
    tmux.enable = true;
    starship.enable = true;

    lazyvim.enable = true;
    zed.enable = true;

    claude.enable = true;
    codex.enable = true;
    cursor.enable = false;
    opencode.enable = true;

    languages = {
      angular.enable = true;
      astro.enable = true;
      c.enable = true;
      java.enable = true;
      nix.enable = true;
      php.enable = true;
      go.enable = true;
      typescript = {
        enable = true;
        packages = with pkgs; [
          yarn-berry
          bun
        ];
      };
    };
  };
}
