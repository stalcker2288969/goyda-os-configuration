{ pkgs, themeSettings, ... }:

{
  home.packages = [
    pkgs.hyprpaper
  ];

  xdg.configFile."hypr/hyprpaper.conf".text = ''
    wallpaper {
      monitor = HDMI-A-1
      path = ${themeSettings.wallpaper}
      fit_mode = cover
    }

    wallpaper {
      monitor = HDMI-A-2
      path = ${themeSettings.wallpaper}
      fit_mode = cover
    }
  '';
}