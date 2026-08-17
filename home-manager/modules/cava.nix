{ pkgs, ... }: {
  home.packages = with pkgs; [
    cava
  ];

  xdg.configFile."cava/config".text = ''
    [general]
    framerate = 60
    bars = 0

    [input]
    method = pipewire
    source = auto

    [output]
    method = ncurses

    [color]
    gradient = 1
    gradient_count = 7

    gradient = 1

    gradient_color_1 = '#94e2d5'
    gradient_color_2 = '#89dceb'
    gradient_color_3 = '#74c7ec'
    gradient_color_4 = '#89b4fa'
    gradient_color_5 = '#cba6f7'
    gradient_color_6 = '#eba0ac'
    gradient_color_7 = '#f38ba8'
  '';
}