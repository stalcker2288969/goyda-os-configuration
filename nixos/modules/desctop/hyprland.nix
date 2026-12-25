{ pkgs, themeSettings, ... }:
{
  programs.hyprland = {
    enable = true;
    xwayland.enable = true;
    # Only one session manager should own graphical-session.target.
    withUWSM = false;
  };

  # X11 greeter; Hyprland itself remains a Wayland session.
  # Xfce is an independent selectable rescue desktop.
  services.xserver = {
    enable = true;
    desktopManager.xfce.enable = true;
  };
  services.displayManager = {
    defaultSession = "hyprland";
    sddm = {
      enable = true;
      wayland.enable = false;
    };
  };

  environment.systemPackages = with pkgs; [
    kitty
    nautilus
    wofi
    wl-clipboard
    grim
    slurp
    swaybg
    networkmanagerapplet
    libnotify
    hyprpolkitagent
    hyprlock
    brightnessctl
    catppuccin-cursors.macchiatoDark
  ];

  # Hyprland's NixOS module already installs the Hyprland portal.
  xdg.portal.extraPortals = [ pkgs.xdg-desktop-portal-gtk ];
  xdg.portal.config.hyprland.default = [ "hyprland" "gtk" ];
  xdg.portal.xdgOpenUsePortal = true;

  security.polkit.enable = true;
  systemd.packages = [ pkgs.hyprpolkitagent ];
  # The Home Manager module alone does not register PAM authentication.
  security.pam.services.hyprlock = { };

  programs.dconf.enable = true;
  environment.sessionVariables = {
    NIXOS_OZONE_WL = "1";
    XCURSOR_THEME = themeSettings.cursor.name;
    XCURSOR_SIZE = toString themeSettings.cursor.size;
    HYPRCURSOR_THEME = themeSettings.cursor.name;
    HYPRCURSOR_SIZE = toString themeSettings.cursor.size;
  };
  hardware.graphics.enable = true;
}
