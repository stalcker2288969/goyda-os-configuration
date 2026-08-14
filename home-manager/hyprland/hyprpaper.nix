{ pkgs, config, themeSettings, ... }:

let
  wallpaperPath = "${themeSettings.wallpaper}";
in {
  
  home.packages = with pkgs; [
    hyprpaper
  ];
 
  home.file.".local/share/wallpapers/tahu26.jpg".source = themeSettings.wallpaper;

  xdg.configFile."hypr/hyprpaper.conf".text = ''
    preload = ${wallpaperPath}
    wallpaper = ,${wallpaperPath}
  '';
}