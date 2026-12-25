{ config, lib, themeSettings, ... }:
{
  wayland.windowManager.hyprland = {
    enable = true;
    # The NixOS module owns the compositor and portal.
    package = null;
    portalPackage = null;
    configType = "lua";

    # Plain Hyprland session, so Home Manager owns graphical-session.target.
    systemd.enable = true;
    systemd.variables = [
      "DISPLAY" "HYPRLAND_INSTANCE_SIGNATURE" "WAYLAND_DISPLAY"
      "XDG_CURRENT_DESKTOP" "XDG_SESSION_TYPE"
      "XCURSOR_THEME" "XCURSOR_SIZE" "XCURSOR_PATH"
      "HYPRCURSOR_THEME" "HYPRCURSOR_SIZE"
    ];
    extraConfig = ''
      hl.env("XCURSOR_THEME", ${builtins.toJSON config.home.pointerCursor.name})
      hl.env("XCURSOR_SIZE", "${toString config.home.pointerCursor.size}")
      hl.env("HYPRCURSOR_THEME", ${builtins.toJSON config.home.pointerCursor.name})
      hl.env("HYPRCURSOR_SIZE", "${toString config.home.pointerCursor.size}")
      ${builtins.readFile ./hyprland.lua}
      ${lib.optionalString ((themeSettings.monitorConfig or null) != null) (builtins.readFile themeSettings.monitorConfig)}
    '';
  };
}
