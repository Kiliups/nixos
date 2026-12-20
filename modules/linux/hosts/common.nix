{
  config,
  host,
  pkgs,
  ...
}:
{
  imports = [
    ../nixos/displaymanager.nix
    ../nixos/niri.nix
  ];

  boot = {
    kernelPackages = pkgs.linuxPackages_latest;
    plymouth.enable = true;
    consoleLogLevel = 0;
    kernelParams = [
      "quiet"
      "splash"
      "loglevel=3"
      "rd.udev.log_level=3"
    ];

    loader = {
      grub = {
        enable = true;
        device = "nodev";
        efiSupport = true;
        theme = ../../../config/catppuccin-macchiato-grub-theme;
        splashImage = ../../../config/catppuccin-macchiato-grub-theme/background.png;
      };

      timeout = 3;
      efi.canTouchEfiVariables = true;
    };
  };

  nixpkgs.config = {
    allowUnfree = true;
    permittedInsecurePackages = [ "firefox-esr-140-bin-unwrapped-140.17.0esr" ];
  };

  zramSwap = {
    enable = true;
    memoryPercent = 100;
  };

  boot.kernel.sysctl = {
    "vm.swappiness" = 180;
    "vm.page-cluster" = 0;
    "vm.watermark_boost_factor" = 0;
    "vm.watermark_scale_factor" = 125;
  };

  systemd.oomd = {
    enableRootSlice = true;
    enableUserSlices = true;
  };

  systemd.slices = {
    "-".sliceConfig.ManagedOOMSwap = "kill";
    user.sliceConfig.ManagedOOMMemoryPressureLimit = "60%";
  };

  hardware.graphics = {
    enable = true;
    enable32Bit = true;
  };

  system.stateVersion = "26.11";

  nix = {
    settings = {
      experimental-features = [
        "nix-command"
        "flakes"
      ];
      auto-optimise-store = true;
    };

    daemonCPUSchedPolicy = "idle";
    daemonIOSchedClass = "idle";

    gc = {
      automatic = true;
      dates = "weekly";
      options = "--delete-older-than 7d";
    };
  };

  stylix = {
    enable = true;
    enableReleaseChecks = !(config.stylix.release == "26.11" && config.system.nixos.release == "27.05");
    base16Scheme = "${pkgs.base16-schemes}/share/themes/catppuccin-macchiato.yaml";
    image = ../../../config/wallpaper.png;
    polarity = "dark";
    cursor = {
      package = pkgs.adwaita-icon-theme;
      name = "Adwaita";
      size = 24;
    };
    targets = {
      grub.enable = false;
      kmscon.enable = false;
      plymouth.logoAnimated = false;
      qt.enable = false;
      regreet.enable = true;
    };
  };

  networking.networkmanager = {
    enable = true;
    plugins = with pkgs; [ networkmanager-openvpn ];
  };

  networking.firewall.checkReversePath = "loose";

  environment.systemPackages = with pkgs; [
    iw
    mpv
    openfortivpn
    openssl
    vulkan-tools
    kdePackages.ark
    kdePackages.dolphin
    kdePackages.dolphin-plugins
    kdePackages.ffmpegthumbs
    kdePackages.filelight
    kdePackages.gwenview
    kdePackages.kate
    kdePackages.kdegraphics-thumbnailers
    kdePackages.kio-extras
    kdePackages.okular
    kdePackages.partitionmanager
  ];

  qt.enable = true;

  environment.sessionVariables = {
    NIXOS_OZONE_WL = "1";
    QT_QPA_PLATFORM = "wayland;xcb";
    SDL_VIDEODRIVER = "wayland,x11";
  };

  security.rtkit.enable = true;

  services = {
    displayManager.defaultSession = "niri";
    tailscale.enable = true;
    pulseaudio.enable = false;

    pipewire = {
      enable = true;
      alsa.enable = true;
      alsa.support32Bit = true;
      pulse.enable = true;
    };

    power-profiles-daemon.enable = true;

    printing.enable = true;

    xserver.xkb.layout = "de";
  };

  security.pam.services.login.fprintAuth = false;

  hardware.bluetooth = {
    enable = true;
    powerOnBoot = true;
  };

  time.timeZone = "Europe/Berlin";
  i18n.defaultLocale = "de_DE.UTF-8";

  console.keyMap = "de";

  fonts.packages = with pkgs; [
    nerd-fonts.jetbrains-mono
  ];

  programs.zsh.enable = true;

  programs.nix-ld.enable = true;

  system.activationScripts.restartHomeManager.text = ''
    echo home-manager-${host.username}.service >> /run/nixos/activation-restart-list
  '';

  virtualisation.docker.enable = true;

  users.users.${host.username} = {
    isNormalUser = true;
    description = host.name;
    shell = pkgs.zsh;
    extraGroups = [
      "networkmanager"
      "wheel"
      "docker"
    ];
  };
}
