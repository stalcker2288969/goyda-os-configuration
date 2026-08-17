{ pkgs, ... }: {
  services.flatpak.enable = true;

  environment.sessionVariables = {
    XCURSOR_THEME = "Catppuccin-Macchiato-Dark-Cursors";
    XCURSOR_SIZE = "24";
  };
}