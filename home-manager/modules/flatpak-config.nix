{ config, lib, ... }:
let
  cursor = config.home.pointerCursor;
  cursorDir = "${cursor.package}/share/icons";
  gtkTheme = config.gtk.theme.name;
in {
  # Stylix already manages this file for its GTK theme. Keep that entry and
  # expose only the cursor assets read-only inside Flatpak sandboxes.
  xdg.dataFile."flatpak/overrides/global".text = lib.mkForce ''
    [Context]
    filesystems=${config.home.homeDirectory}/.themes/${gtkTheme}:ro;${cursorDir}:ro;

    [Environment]
    GTK_THEME=${gtkTheme}
    XCURSOR_THEME=${cursor.name}
    XCURSOR_SIZE=${toString cursor.size}
    XCURSOR_PATH=${cursorDir}:/run/host/user-share/icons:/run/host/share/icons:/usr/share/icons
  '';
}
