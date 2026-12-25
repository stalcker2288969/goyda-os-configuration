{ pkgs, ... }: {
  home.packages = with pkgs; [
    papirus-icon-theme
    pcmanfm-qt
  ];
  # Stylix owns Qt platformTheme and style (qtct + its generated theme).
  # Defining them independently conflicts with the Home Manager module.
}
