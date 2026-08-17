{ pkgs, inputs, themeSettings, ... }: {
  imports = [ 
      inputs.stylix.homeModules.stylix
   ];

  home.packages = with pkgs; [
    catppuccin-cursors
    dejavu_fonts
    noto-fonts
    noto-fonts-lgc-plus
    texlivePackages.hebrew-fonts
    noto-fonts-color-emoji
    font-awesome
    powerline-fonts
    powerline-symbols
    nerd-fonts.jetbrains-mono
  ];

  stylix = {
    enable = true;
    polarity = "dark";
    base16Scheme = builtins.toPath ../../assets/themes/catppuccin-mocha-custom.yaml;

    targets = {
      neovim.enable = false;
      waybar.enable = false;
      wofi.enable = false;
      hyprland.enable = false;
      hyprlock.enable = false;
      cava.enable = false;
      gtk.enable = true;
    };

    cursor = {
      name = "Catppuccin-Macchiato-Dark-Cursors";
      size = 24;
      package = pkgs.catppuccin-cursors.macchiatoDark;
    };

    fonts = {
      emoji = {
        name = "Noto Color Emoji";
        package = pkgs.noto-fonts-color-emoji;
      };
      monospace = {
        name = "JetBrainsMono Nerd Font";
        package = pkgs.nerd-fonts.jetbrains-mono;
      };
      sansSerif = {
        name = "Noto Sans";
        package = pkgs.noto-fonts;
      };
      serif = {
        name = "Noto Serif";
        package = pkgs.noto-fonts;
      };

      sizes = {
        terminal = 13;
        applications = 11;
      };
    };

    icons = {
      enable = true;
      package = pkgs.papirus-icon-theme;
      dark = "Papirus-Dark";
      light = "Papirus-Light";
    };
    
    image = themeSettings.wallpaper;
  };
}
