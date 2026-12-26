{ config, ... }:
{
  home.packages = [ config.services.hyprpaper.package ];

  services.hyprpaper = {
    enable = true;
    systemdTarget = "hyprland-session.target";
    settings.wallpaper = [{
      monitor = "";
      path = "${config.xdg.stateHome}/goyda-orbit/wallpaper.png";
      fit_mode = "cover";
    }];
  };
}
