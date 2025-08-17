{ pkgs, ... }:
{
  xdg.dataFile."flatpak/overrides/global".text = ''
    [Context]
    filesystems=xdg-config/qt5ct:ro;xdg-config/qt6ct:ro;xdg-data/icons:ro

    [Environment]
    GTK_THEME=Catppuccin-Mocha
    ICON_THEME=Papirus-Dark
    XCURSOR_THEME=Catppuccin-Macchiato-Dark-Cursors
    XCURSOR_SIZE=24
  '';
}
