{
  config,
  host,
  pkgs,
  pkgs-master,
  ...
}:
{
  imports = [
    ../common.nix
  ];

  services.xserver.videoDrivers = [ "nvidia" ];

  hardware.nvidia = {
    modesetting.enable = true;

    powerManagement.enable = true;

    powerManagement.finegrained = false;

    open = false;

    nvidiaSettings = true;

    package = config.boot.kernelPackages.nvidiaPackages.stable;
  };

  services.ollama = {
    enable = true;
    package = pkgs-master.ollama-cuda;
  };

  # steam and gaming
  programs = {
    steam = {
      enable = true;
      gamescopeSession.enable = true;
      package = pkgs.steam.override {
        extraEnv = {
          MANGOHUD = true;
          DXVK_CONFIG = "dxvk.trackPipelineLifetime = True; dxvk.numCompilerThreads = 4";
          LD_PRELOAD = "${pkgs.gamemode.lib}/lib/libgamemodeauto.so.0";
        };
      };
      extraPackages = [ pkgs.mangohud ];
      extraCompatPackages = [ pkgs.proton-ge-bin ];
    };
    gamemode.enable = true;
  };

  users.users.${host.username}.extraGroups = [ "gamemode" ];

  environment.systemPackages = with pkgs; [
    (llama-cpp.override { cudaSupport = true; })
    lutris
    mangohud
  ];
}
