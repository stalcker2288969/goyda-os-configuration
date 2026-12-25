{ pkgs, ... }:

{
  programs.waybar = {
    enable = true;
    package = pkgs.waybar;
  };

  xdg.configFile."waybar/config".text = ''
    {
      "layer": "top",
      "position": "top",
      "height": 56,

      "modules-left": [
        "group/left"
      ],

      "modules-center": [
        "mpris"
      ],

      "modules-right": [
        "group/right"
      ],

      "group/left": {
        "orientation": "horizontal",
        "modules": [
          "bluetooth",
          "network",
          "hyprland/workspaces",
          "wlr/taskbar"
        ]
      },

      "group/right": {
        "orientation": "horizontal",
        "modules": [
          "cpu",
          "memory",
          "temperature",
          "network#speed",
          "pulseaudio",
          "battery",
          "hyprland/language",
          "tray",
          "clock",
          "custom/menu"
        ]
      },
      "hyprland/workspaces": {
        "format": "{name}",
        "format-icons": {
          "default": ""
        },
        "persistent-workspaces": {
          "*": 5
        },
        "on-click": "activate",
        "sort-by-number": true
      },

      "wlr/taskbar": {
        "format": "{icon}",
        "icon-size": 17,
        "icon-theme": "Papirus-Dark",
        "tooltip-format": "{title}",
        "on-click": "activate",
        "on-click-middle": "close",
        "ignore-list": {
          "class": []
        }
      },

      "cava": {
        "cava_config": "$HOME/.config/cava/config",
        "framerate": 30,
        "autosens": 1,
        "bars": 8,
        "lower_cutoff_freq": 50,
        "higher_cutoff_freq": 10000,
        "method": "pulse",
        "source": "auto",
        "reverse": 0,
        "monstercat": 0,
        "waves": 0,
        "bar_delimiter": 0,
        "format-icons": ["▁", "▂", "▃", "▄", "▅", "▆", "▇", "█"],
        "on-click": "playerctl play-pause"
      },

      "mpris": {
        "format": "󰎆   {artist} — {title}",
        "format-paused": "󰏤   {artist} — {title}",
        "format-stopped": "󰎆   Nothing playing",
        "format-disconnected": "󰎆   No player",

        "tooltip-format": "{player}\n{title}\n{artist}\n{album}",

        "on-click": "playerctl play-pause",
        "on-click-middle": "playerctl next",
        "on-click-right": "playerctl previous",

        "max-length": 48
      },

      "network": {
        "format-wifi": "󰖩",
        "format-ethernet": "󰈀",
        "format-disconnected": "󰖪",
        "tooltip-format": "{ifname}\n{essid}\n{ipaddr}",
        "on-click": "nm-connection-editor"
      },

      "network#speed": {
        "interface": "auto",
        "format": "󰇚 {bandwidthDownBytes}",
        "interval": 2,
        "tooltip-format": "Download: {bandwidthDownBytes}\nUpload: {bandwidthUpBytes}"
      },

      "bluetooth": {
        "format": "󰂯",
        "format-connected": "󰂯",
        "format-disabled": "󰂲",
        "format-off": "󰂲",
        "tooltip-format": "{status}\n{device_enumerate}",
        "on-click": "blueman-manager"
      },

      "pulseaudio": {
        "format": "{icon} {volume}%",
        "format-muted": "󰖁",

        "format-icons": {
          "default": [
            "󰕿",
            "󰖀",
            "󰕾"
          ]
        },

        "scroll-step": 5,

        "on-click": "pavucontrol",
        "on-click-right": "pactl set-sink-mute @DEFAULT_SINK@ toggle",

        "tooltip-format": "{desc}\nVolume: {volume}%"
      },

      "cpu": {
        "format": "󰻠 {usage}%",
        "interval": 2,
        "tooltip-format": "CPU: {usage}%"
      },

      "memory": {
        "format": "󰍛 {percentage}%",
        "interval": 2,
        "tooltip-format": "RAM: {percentage}%"
      },

      "temperature": {
        "critical-threshold": 80,
        "format": "󰔏 {temperatureC}°C",
        "interval": 2,
        "tooltip-format": "Temperature: {temperatureC}°C"
      },

      "battery": {
        "format": "{icon} {capacity}%",
        "format-charging": "󰂄 {capacity}%",
        "format-plugged": "󰂄 {capacity}%",

        "format-icons": [
          "󰂎",
          "󰁺",
          "󰁻",
          "󰁼",
          "󰁽",
          "󰁾",
          "󰁿",
          "󰂀",
          "󰂁",
          "󰂂",
          "󰁹"
        ],

        "states": {
          "warning": 30,
          "critical": 15
        },

        "tooltip-format": "Battery: {capacity}%\nStatus: {status}"
      },

      "clock": {
        "format": "󰥔 {:%H:%M}",
        "format-alt": "󰃭 {:%d.%m.%Y}",
        "tooltip-format": "<big>{:%A, %d %B}</big>\n<tt>{calendar}</tt>",
        "on-click": "toggle"
      },

      "hyprland/language": {
        "format": "{}",
        "format-en": "󰌌 EN",
        "format-ru": "󰌌 RU",
        "on-click": "hyprctl switchxkblayout all next"
      },

      "custom/menu": {
        "format": "☰",
        "tooltip": false,
        "on-click": "wlogout"
      }
    }
  '';

  xdg.configFile."waybar/style.css".text = ''
    /*
     * ╔══════════════════════════════════════════════════════════════╗
     * ║                         WAYBAR                              ║
     * ║              Catppuccin Macchiato / Unified                ║
     * ╚══════════════════════════════════════════════════════════════╝
     */

    * {
      border: none;
      margin: 0;
      padding: 0;

      font-family: "JetBrainsMono Nerd Font", "Noto Color Emoji", sans-serif;
      font-size: 13px;

      min-height: 0;
    }


    /*
     * ══════════════════════════════════════════════════════════════
     * WAYBAR
     * ══════════════════════════════════════════════════════════════
     */

    window#waybar {
      background: transparent;
      color: #cdd6f4;
    }


    /*
     * ══════════════════════════════════════════════════════════════
     * LEFT GROUP
     *
     * bluetooth + network + workspaces + taskbar
     * ══════════════════════════════════════════════════════════════
     */

    #group-left {
      background: rgba(30, 30, 46, 0.88);

      border-radius: 18px;

      margin-top: 7px;
      margin-bottom: 13px;
      margin-left: 7px;

      padding: 0 5px;

      color: #cdd6f4;

      box-shadow:
        0 2px 10px rgba(0, 0, 0, 0.12);
    }


    /*
     * ══════════════════════════════════════════════════════════════
     * LEFT MODULES
     * ══════════════════════════════════════════════════════════════
     */

    #bluetooth,
    #network,
    #workspaces,
    #taskbar {
      background: transparent;

      box-shadow: none;

      margin-top: 0;
      margin-bottom: 0;

      color: #cdd6f4;
    }


    /*
     * BLUETOOTH
     */

    #bluetooth {
      padding: 5px 9px;

      border-radius: 13px;

      color: #cdd6f4;
    }


    /*
     * NETWORK
     */

    #network {
      padding: 5px 9px;

      border-radius: 13px;

      color: #89b4fa;
    }


    /*
     * WORKSPACES
     */

    #workspaces {
      padding: 3px 4px;

      border-radius: 14px;
    }

    #workspaces button {
      min-width: 27px;
      min-height: 26px;

      padding: 0 5px;
      margin: 0 1px;

      border-radius: 13px;

      color: #7f849c;
      background: transparent;

      transition:
        background 0.15s ease,
        color 0.15s ease;
    }

    #workspaces button:hover {
      background: rgba(255, 255, 255, 0.08);

      color: #cdd6f4;
    }

    #workspaces button.active {
      background: #cdd6f4;

      color: #1e1e2e;
    }

    #workspaces button.urgent {
      background: #f38ba8;

      color: #1e1e2e;
    }


    /*
     * TASKBAR
     */

    #taskbar {
      padding: 3px 4px;

      border-radius: 14px;
    }

    #taskbar button {
      min-width: 26px;
      min-height: 26px;

      padding: 0 5px;
      margin: 0 1px;

      border-radius: 13px;

      background: transparent;
    }

    #taskbar button:hover {
      background: rgba(255, 255, 255, 0.08);
    }

    #taskbar button.active {
      background: rgba(205, 214, 244, 0.15);
    }


    /*
     * ══════════════════════════════════════════════════════════════
     * CAVA
     *
     * Отдельная капсула после левой группы
     * ══════════════════════════════════════════════════════════════
     */

    #cava {
      background: rgba(30, 30, 46, 0.88);

      border-radius: 18px;

      padding: 4px 12px;

      min-width: 55px;

      margin-top: 7px;
      margin-bottom: 13px;
      margin-left: 5px;

      color: #cba6f7;

      font-size: 14px;
      letter-spacing: 1px;

      box-shadow:
        0 2px 10px rgba(0, 0, 0, 0.12);
    }

    #cava:hover {
      background: rgba(49, 50, 68, 0.94);
    }


    /*
     * ══════════════════════════════════════════════════════════════
     * CENTER — MPRIS
     * ══════════════════════════════════════════════════════════════
     */

    #mpris {
      background: rgba(30, 30, 46, 0.93);

      border-radius: 0 0 20px 20px;

      padding: 9px 20px 10px 20px;

      min-width: 250px;

      margin-top: 0;
      margin-bottom: 16px;

      color: #cdd6f4;

      font-size: 13px;
      font-weight: 600;

      box-shadow:
        0 4px 18px rgba(0, 0, 0, 0.16);
    }

    #mpris:hover {
      background: rgba(49, 50, 68, 0.96);
    }


    /*
     * ══════════════════════════════════════════════════════════════
     * RIGHT GROUP
     *
     * cpu + memory + temperature + network + audio +
     * battery + language + clock + menu
     * ══════════════════════════════════════════════════════════════
     */

    #group-right {
      background: rgba(30, 30, 46, 0.88);

      border-radius: 18px;

      margin-top: 7px;
      margin-bottom: 13px;
      margin-right: 7px;

      padding: 0 5px;

      color: #cdd6f4;

      box-shadow:
        0 2px 10px rgba(0, 0, 0, 0.12);
    }


    /*
     * ══════════════════════════════════════════════════════════════
     * RIGHT MODULES
     * ══════════════════════════════════════════════════════════════
     */

    #cpu,
    #memory,
    #temperature,
    #network.speed,
    #pulseaudio,
    #battery,
    #language,
    #clock,
    #custom-menu {
      background: transparent;

      border-radius: 12px;

      margin-top: 0;
      margin-bottom: 0;

      box-shadow: none;

      padding-top: 5px;
      padding-bottom: 5px;
    }


    /*
     * CPU
     */

    #cpu {
      padding-left: 8px;
      padding-right: 8px;

      color: #f9e2af;
    }


    /*
     * MEMORY
     */

    #memory {
      padding-left: 8px;
      padding-right: 8px;

      color: #a6e3a1;
    }


    /*
     * TEMPERATURE
     */

    #temperature {
      padding-left: 8px;
      padding-right: 8px;

      color: #fab387;
    }


    /*
     * NETWORK SPEED
     */

    #network.speed {
      padding-left: 8px;
      padding-right: 8px;

      color: #89b4fa;
    }


    /*
     * PULSEAUDIO
     */

    #pulseaudio {
      padding-left: 8px;
      padding-right: 8px;

      color: #cba6f7;
    }


    /*
     * BATTERY
     */

    #battery {
      padding-left: 8px;
      padding-right: 8px;

      color: #a6e3a1;
    }

    #battery.warning {
      color: #f9e2af;
    }

    #battery.critical {
      color: #f38ba8;
    }


    /*
     * LANGUAGE
     */

    #language {
      padding-left: 9px;
      padding-right: 9px;

      color: #cdd6f4;
    }


    /*
     * CLOCK
     */

    #clock {
      padding-left: 11px;
      padding-right: 11px;

      color: #f5c2e7;
    }


    /*
     * MENU
     */

    #custom-menu {
      min-width: 20px;

      padding-left: 10px;
      padding-right: 10px;

      color: #cdd6f4;

      font-size: 15px;
    }


    /*
     * ══════════════════════════════════════════════════════════════
     * HOVER — RIGHT
     * ══════════════════════════════════════════════════════════════
     */

    #group-right #cpu:hover,
    #group-right #memory:hover,
    #group-right #temperature:hover,
    #group-right #network.speed:hover,
    #group-right #pulseaudio:hover,
    #group-right #battery:hover,
    #group-right #language:hover,
    #group-right #clock:hover,
    #group-right #custom-menu:hover {
      background: rgba(255, 255, 255, 0.06);
    }


    /*
     * HOVER — LEFT
     */

    #group-left #bluetooth:hover,
    #group-left #network:hover,
    #group-left #workspaces:hover,
    #group-left #taskbar:hover {
      background: rgba(255, 255, 255, 0.06);
    }


    /*
     * ══════════════════════════════════════════════════════════════
     * STATES
     * ══════════════════════════════════════════════════════════════
     */

    #pulseaudio.muted {
      color: #f38ba8;
    }

    #network.disconnected {
      color: #f38ba8;
    }

    #bluetooth.disabled {
      color: #6c7086;
    }

    #cpu.warning,
    #memory.warning,
    #temperature.warning {
      color: #f9e2af;
    }

    #cpu.critical,
    #memory.critical,
    #temperature.critical {
      color: #f38ba8;
    }
  '';
}
