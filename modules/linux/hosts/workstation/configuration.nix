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

  nix.settings = {
    extra-substituters = [ "https://cache.nixos-cuda.org" ];
    extra-trusted-public-keys = [
      "cache.nixos-cuda.org:74DUi4Ye579gUqzH4ziL9IyiJBlDpMRn9MBN8oNan9M="
    ];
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
    (pkgs-master.llama-cpp.override { cudaSupport = true; })
    lutris
    mangohud
  ];
}
