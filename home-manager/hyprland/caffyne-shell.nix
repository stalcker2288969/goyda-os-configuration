{ pkgs, config, caffyne-shell, ... }:

{
  home.packages = with pkgs; [
    caffyne-shell.packages.${pkgs.system}.default
    swww
  ];
}