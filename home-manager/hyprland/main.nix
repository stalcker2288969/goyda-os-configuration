{ pkgs, ... }: {
  wayland.windowManager.hyprland = {
    enable = true;
    systemd.enable = false; # Запуск Hyprland через systemd — в новых версиях конкуренция с UWSM
    configType = "hyprlang";

    settings = {
      env = [
        # Electron, Qt и другие приложения на Wayland
        "NIXOS_OZONE_WL=1"
        "XDG_CURRENT_DESKTOP=Hyprland"
        "XDG_SESSION_TYPE=wayland"
        "XDG_SESSION_DESKTOP=Hyprland"
        "QT_QPA_PLATFORM=wayland"
        "XDG_SCREENSHOTS_DIR=$HOME/Pictures/Screenshots"
        "XCURSOR_THEME=Catppuccin-Mocha-Dark-Cursors"
        "XCURSOR_SIZE=24"
      ];

      monitor = [
        "HDMI-A-2, 1920x1080, 0x0, 1"
        "HDMI-A-1, 1920x1080, 1920x0, 1"
        "HDMI-A-1,addreserved,0,0,0,0"
      ];

      "$mainMod" = "SUPER";
      "$terminal" = "kitty";
      "$fileManager" = "nautilus";
      "$menu" = "anyrun";
      #"$menu" = "wofi --show drun";
      "$editor" = "code";
      "$browser" = "firefox";
      exec-once = [
        "dbus-update-activation-environment --systemd WAYLAND_DISPLAY XDG_CURRENT_DESKTOP"
        "systemctl --user start xdg-desktop-portal xdg-desktop-portal-hyprland"
        "anyrun daemon"
        "waybar"
        "nm-applet"
        "kitty"
        "hyprpaper"
        #"hyprpanel"
        "[workspace 3 silent] firefox"
        "[workspace 4 silent] telegram-desktop"
        #"nwg-dock-hyprland -p bottom"
        #"swaybg -i ~/wallpapers/wallpaper.jpg" # если есть обои
      ];

      input = {
        kb_layout = "us,ru";
        kb_options = "grp:alt_shift_toggle";
        follow_mouse = 1;
        natural_scroll = false;
        touchpad = {
          disable_while_typing = true;
          tap-to-click = true;
          natural_scroll = true;
        };
      };

      bind = [
        "$mainMod, Q, exec, $terminal"
        "$mainMod, T, exec, $fileManager"
        #"$mainMod, R, exec, $menu"
        "$mainMod, TAB, exec, $menu"
        "$mainMod, E, exec, $editor"
        #"$mainMod SHIFT, R, exec, pkill waybar && waybar"
        "$mainMod, C, killactive"
        "$mainMod, F, fullscreen"
        "$mainMod, V, togglefloating"
        "$mainMod, Return, exec, $terminal"
        "$mainMod, M, exit"
        "$mainMod, B, exec, $browser"
        "$mainMod, P, pseudo" #dwindle
        "$mainMod, J, layoutmsg, togglesplit" #dwindle
        "$mainMod SHIFT, L, exec, hyprlock"
        "$mainMod SHIFT, W, exec, nwg-dock-hyprland"

        #Picker
        "$mainMod SHIFT, P, exec, hyprpicker"
        #Screenshots
        "$mainMod, S, exec, grim ~/Pictures/screenshot-$(date +%Y-%m-%d_%H-%M-%S).png"
        "$mainMod SHIFT, S, exec, grim -g \"$(slurp)\" ~/Pictures/screenshot-$(date +%Y-%m-%d_%H-%M-%S).png"

        # Moving focus
        "$mainMod, left, movefocus, l"
        "$mainMod, right, movefocus, r"
        "$mainMod, up, movefocus, u"
        "$mainMod, down, movefocus, d"

        # Moving windows
        "$mainMod SHIFT, left,  swapwindow, l"
        "$mainMod SHIFT, right, swapwindow, r"
        "$mainMod SHIFT, up,    swapwindow, u"
        "$mainMod SHIFT, down,  swapwindow, d"

        # Resizeing windows                   X  Y
        "$mainMod CTRL, left,  resizeactive, -60 0"
        "$mainMod CTRL, right, resizeactive,  60 0"
        "$mainMod CTRL, up,    resizeactive,  0 -60"
        "$mainMod CTRL, down,  resizeactive,  0  60"

        # Switching workspaces
        "$mainMod, 1, workspace, 1"
        "$mainMod, 2, workspace, 2"
        "$mainMod, 3, workspace, 3"
        "$mainMod, 4, workspace, 4"
        "$mainMod, 5, workspace, 5"
        "$mainMod, 6, workspace, 6"
        "$mainMod, 7, workspace, 7"
        "$mainMod, 8, workspace, 8"
        "$mainMod, 9, workspace, 9"
        "$mainMod, 0, workspace, 10"

        # Moving windows to workspaces
        "$mainMod SHIFT, 1, movetoworkspacesilent, 1"
        "$mainMod SHIFT, 2, movetoworkspacesilent, 2"
        "$mainMod SHIFT, 3, movetoworkspacesilent, 3"
        "$mainMod SHIFT, 4, movetoworkspacesilent, 4"
        "$mainMod SHIFT, 5, movetoworkspacesilent, 5"
        "$mainMod SHIFT, 6, movetoworkspacesilent, 6"
        "$mainMod SHIFT, 7, movetoworkspacesilent, 7"
        "$mainMod SHIFT, 8, movetoworkspacesilent, 8"
        "$mainMod SHIFT, 9, movetoworkspacesilent, 9"
        "$mainMod SHIFT, 0, movetoworkspacesilent, 10"

        # Scratchpad
        "$mainMod,       A, togglespecialworkspace,  magic"
        "$mainMod SHIFT, A, movetoworkspace, special:magic"

      ];

      bindm = [
        "$mainMod, mouse:272, movewindow"
        "$mainMod, mouse:273, resizewindow"
      ];

      general = {
        gaps_in = 7;
        gaps_out = 15;
        gaps_workspaces = 50;
        border_size = 1;
        resize_on_border = true;
        allow_tearing = false;
        "col.active_border" = "rgba(5e81acff) rgba(88c0d0ff) 45deg";
        "col.inactive_border" = "rgba(3b4252aa)";
        layout = "master";
      };

      #dwindle = {
      #  pseudotile = true; # Master switch for pseudotiling. Enabling is bound to mainMod + P in the keybinds section below
      #  preserve_split = true; # You probably want this
      #};

      # See https://wiki.hyprland.org/Configuring/Master-Layout/ for more
      #master = {
      #    new_status = "master";
      #};

      animations = {
        enabled = true;
        bezier = "myBezier, 0.05, 0.9, 0.1, 1.05";
        animation = [
          "windows, 1, 7, myBezier"
          "windowsOut, 1, 7, default, popin 80%"
          "border, 1, 10, default"
          "fade, 1, 7, default"
          "workspaces, 1, 6, default"
        ];
      };

      decoration = {
        rounding = 15;

        blur = {
          enabled = true;
          size = 6;
          passes = 3;
        };

        active_opacity = 1.0;
        inactive_opacity = 0.87;

        dim_inactive = false;
        dim_strength = 0.1;
        dim_special = 0;

        shadow = {
            enabled = true;
            range = 4;
            render_power = 3;
            color = "rgba(1a1a1aee)";
        };

        #shadow = {
        #  enabled = false;
        #};
      };

      windowrule = [
        "match:class ^$, match:title ^$, match:xwayland true, match:float true, match:fullscreen false, match:pin false, no_initial_focus true"
        "match:class .*, suppress_event maximize"
        "match:class (kvantummanager|qt5ct|qt6ct|blueman-manager), float true"

        "match:class ^kitty$, float true"
        "match:class ^kitty$, center true"

        "match:class ^imv$, float true"

        "match:class ^org\\.gnome\\.Nautilus$, opacity 0.8"
      ];
    };
  };
}
