{ config, pkgs, themeSettings, ... }: {
  programs.hyprland = {
    enable = true;
    xwayland.enable = true;
    withUWSM = true;
  };
  
  environment.systemPackages = with pkgs; [
    # базовое окружение
    kitty
    nautilus
    wofi
    wl-clipboard
    grim
    slurp
    swaybg
    networkmanagerapplet
    libnotify

    qt6.qtwayland
    libsForQt5.qtwayland

    # обязательные зависимости для HyprPanel
    wireplumber
    libgtop
    bluez
    bluez-tools
    networkmanager
    dart-sass
    upower
    gvfs
    gtksourceview3
    libsoup_3
    brightnessctl

    # SDDM Catppuccin
    (catppuccin-sddm.override {
      flavor = "mocha";
      accent = "mauve";
      background = "${themeSettings.lockWallpaper}";
    })

    ];

  xdg.portal = {
    enable = true;
    xdgOpenUsePortal = true;
    extraPortals = [
      pkgs.xdg-desktop-portal-hyprland
      pkgs.xdg-desktop-portal-gtk
    ];
    config = {
      common = {
        default = [ "gtk" ];
      };
      hyprland = {
        default = [ "hyprland" "gtk" ]; # Hyprland отвечает за экраны, GTK — за файлы/диалоги
      };
    };
  };

  # Важно: SDDM должен быть настроен на запуск Hyprland
  services.displayManager.sddm = {
      enable = true;
      wayland.enable = true;

      theme = "catppuccin-mocha-mauve";

      extraPackages = [
        (pkgs.catppuccin-sddm.override {
          flavor = "mocha";
          accent = "mauve";
          background = "${themeSettings.lockWallpaper}";
        })
      ];
  };

  # Обязателен для Wayland + Hyprland
  environment.sessionVariables = {
    NIXOS_OZONE_WL = "1";
    
    WLR_NO_HARDWARE_CURSORS = "1";
  };

  # Включение аппаратного ускорения (если доступно)
  hardware.graphics.enable = true;
}
