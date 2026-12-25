{ ... }:
{
  wayland.windowManager.hyprland = {
    enable = true;
    # The NixOS module owns the compositor and portal.
    package = null;
    portalPackage = null;
    configType = "lua";

    # Plain Hyprland session, so Home Manager owns graphical-session.target.
    systemd.enable = true;
    extraConfig = builtins.readFile ./hyprland.lua;
  };
}
