{ config, pkgs, ... }: {
  programs.hyprland = {
    enable = true;
    withUWSM = false;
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

    # Portal
    xdg-desktop-portal-hyprland
    xdg-desktop-portal-gtk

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
  ];


  xdg.portal = {
    enable = true;

    # УБРАТЬ:
    # wlr.enable = true;

    extraPortals = with pkgs; [
      xdg-desktop-portal-hyprland
      xdg-desktop-portal-gtk
    ];
  };

  # Важно: SDDM должен быть настроен на запуск Hyprland
  services.displayManager.sddm = {
    enable = true;
    wayland.enable = true;
  };

  # Обязателен для Wayland + Hyprland
  environment.sessionVariables = {
    NIXOS_OZONE_WL = "1";
  };

  # Включение аппаратного ускорения (если доступно)
  hardware.graphics.enable = true;
}
