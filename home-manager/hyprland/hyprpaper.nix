{ pkgs, themeSettings, ... }:

{
  home.packages = [
    pkgs.hyprpaper
  ];

  xdg.configFile."hypr/hyprpaper.conf".text = ''
    wallpaper {
      monitor =
      path = ${themeSettings.wallpaper}
      fit_mode = cover
    }
  '';
}
