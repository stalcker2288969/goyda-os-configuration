{ config, ... }:
{
  programs.hyprlock = {
    enable = true;

    settings = {
      general = {
        disable_loading_bar = true;
        hide_cursor = true;

        # Require authentication immediately, including after idle locking.
        grace = 0;

        # Анимация появления
        no_fade_in = false;

        # Не блокировать при пустом пароле
        ignore_empty_input = false;

        # Не завершать hyprlock при ошибке PAM
        immediate_render = true;
      };

      # ╭──────────────────────────────────────────────╮
      # │                  BACKGROUND                   │
      # ╰──────────────────────────────────────────────╯

      background = [
        {
          monitor = "";

          path = "${config.xdg.stateHome}/goyda-orbit/wallpaper.png";

          blur_passes = 3;
          blur_size = 8;

          noise = 0.0117;
          contrast = 0.8916;
          brightness = 0.65;
          vibrancy = 0.1696;
          vibrancy_darkness = 0.0;
        }
      ];

      # ╭──────────────────────────────────────────────╮
      # │                     TIME                     │
      # ╰──────────────────────────────────────────────╯

      label = [
        {
          monitor = "";

          text = "$TIME";

          font_size = 80;
          font_family = "JetBrainsMono Nerd Font";

          color = "rgb(205, 214, 244)";

          position = "0, 135";

          halign = "center";
          valign = "center";

          shadow_passes = 2;
          shadow_size = 4;
          shadow_color = "rgba(17, 17, 27, 0.8)";
        }

        # Дата
        {
          monitor = "";

          text = "cmd[update:60000] date '+%A, %d %B'";

          font_size = 20;
          font_family = "JetBrainsMono Nerd Font";

          color = "rgb(166, 173, 200)";

          position = "0, 55";

          halign = "center";
          valign = "center";

          shadow_passes = 1;
        }

        # Пользователь
        {
          monitor = "";

          text = "$USER";

          font_size = 24;
          font_family = "JetBrainsMono Nerd Font";

          color = "rgb(148, 226, 213)";

          position = "0, -50";

          halign = "center";
          valign = "center";

          shadow_passes = 1;
        }
      ];

      # ╭──────────────────────────────────────────────╮
      # │                 PASSWORD FIELD               │
      # ╰──────────────────────────────────────────────╯

      input-field = [
        {
          monitor = "";

          size = "300, 54";

          position = "0, -115";

          halign = "center";
          valign = "center";

          dots_center = true;

          fade_on_empty = false;

          font_family = "JetBrainsMono Nerd Font";
          font_size = 18;

          font_color = "rgb(205, 214, 244)";

          # Catppuccin Base
          inner_color = "rgba(30, 30, 46, 0.85)";

          # Catppuccin Mauve
          outer_color = "rgb(148, 226, 213)";

          # Когда пароль правильный
          check_color = "rgb(166, 227, 161)";

          # Когда пароль неправильный
          fail_color = "rgb(243, 139, 168)";

          outline_thickness = 2;

          rounding = 16;

          placeholder_text = "<span foreground='#a6adc8'>Введите пароль...</span>";

          # Анимация/тень
          shadow_passes = 2;
          shadow_size = 4;
          shadow_color = "rgba(17, 17, 27, 0.8)";
        }
      ];
    };
  };
}
