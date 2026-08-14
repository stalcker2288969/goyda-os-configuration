{ pkgs, lib, ... }: {
  home.packages = with pkgs; [
    catppuccin-gtk
    papirus-icon-theme
    catppuccin-cursors.mochaDark
  ];

  gtk.enable = true;
  gtk.iconTheme.name = "Papirus-Dark";
  gtk.theme = {
    name = lib.mkForce "Catppuccin-Mocha-Standard-Lavender-Dark";
    package = pkgs.catppuccin-gtk;
  };
  gtk.cursorTheme = {
    name = "Catppuccin-Mocha-Dark-Cursors";
    package = pkgs.catppuccin-cursors.mochaDark;
    size = 24;
  };
}
