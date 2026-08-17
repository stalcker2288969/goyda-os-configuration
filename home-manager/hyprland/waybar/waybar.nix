{ pkgs, ... }: {
  programs.waybar = {
    enable = true;
    package = pkgs.waybar;
  };

  xdg.configFile."waybar/config".text = ''
    {
      "layer": "top",
      "position": "top",
      "height": 42,
      "margin-top": 8,
      "margin-left": 10,
      "margin-right": 10,

      "modules-left": [
        "hyprland/workspaces",
        "wlr/taskbar"
      ],

      "modules-center": [
        "mpris"
      ],

      "modules-right": [
        "network",
        "bluetooth",
        "pulseaudio",
        "cpu",
        "memory",
        "hyprland/language",
        "clock"
      ],

      "hyprland/workspaces": {
        "format": "{icon}",
        "format-icons": {
          "default": "",
          "active": "",
          "urgent": ""
        },
        "persistent-workspaces": {
          "*": 5
        },
        "on-click": "activate",
        "sort-by-number": true
      },

      "wlr/taskbar": {
        "format": "{icon}",
        "icon-size": 18,
        "icon-theme": "Papirus-Dark",
        "tooltip-format": "{title}",
        "on-click": "activate",
        "on-click-middle": "close"
      },

      "mpris": {
        "format": "󰎆  {artist} — {title}",
        "format-paused": "󰏤  {artist} — {title}",
        "format-stopped": "󰎆  Nothing playing",
        "format-disconnected": "󰎆  No player",
        "tooltip-format": "{player} • {title} • {artist}\n{album}",

        "on-click": "playerctl play-pause",
        "on-click-middle": "playerctl next",
        "on-click-right": "playerctl previous",

        "max-length": 45
      },

      "network": {
        "format-wifi": "󰖩  {essid}",
        "format-ethernet": "󰈀  {ifname}",
        "format-disconnected": "󰖪",
        "tooltip-format": "{ifname} • {ipaddr}",
        "on-click": "nm-connection-editor"
      },

      "bluetooth": {
        "format": "󰂯",
        "format-connected": "󰂯 {device_alias}",
        "format-disabled": "󰂲",
        "format-off": "󰂲",
        "tooltip-format": "{status}\n{device_enumerate}",
        "on-click": "blueman-manager"
      },

      "pulseaudio": {
        "format": "{icon}  {volume}%",
        "format-muted": "󰖁  muted",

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
        "format": "󰻠  {usage}%",
        "tooltip-format": "CPU usage: {usage}%"
      },

      "memory": {
        "format": "󰍛  {percentage}%",
        "tooltip-format": "RAM usage: {percentage}%"
      },

      "hyprland/language": {
        "format": "󰌌  {}",
        "format-en": "EN",
        "format-ru": "RU",
        "tooltip": false
      },

      "clock": {
        "format": "󰥔  {:%H:%M}",
        "format-alt": "󰃭  {:%d.%m.%Y}",
        "tooltip-format": "<big>{:%A, %d %B}</big>\n<tt>{calendar}</tt>",
        "on-click": "toggle"
      }
    }
  '';

  xdg.configFile."waybar/style.css".text = ''
    * {
      border: none;
      border-radius: 0;
      padding: 0;
      margin: 0;

      font-family: "JetBrainsMono Nerd Font", "Noto Color Emoji", sans-serif;
      font-size: 13px;

      min-height: 0;
    }

    window#waybar {
      background: transparent;
      color: #cdd6f4;
    }

    /* ─────────────────────────────────────
       LEFT SIDE
       ───────────────────────────────────── */

    #workspaces,
    #taskbar {
      background: rgba(30, 30, 46, 0.94);
      border: 1px solid rgba(108, 112, 134, 0.45);
      border-radius: 14px;

      margin-top: 6px;
      margin-bottom: 0;
      padding: 3px 6px;
    }

    #workspaces {
      margin-left: 4px;
    }

    #taskbar {
      margin-left: 6px;
    }

    #workspaces button {
      min-width: 28px;

      padding: 2px 7px;
      margin: 0 2px;

      border-radius: 9px;

      color: #7f849c;
      background: transparent;

      transition: all 0.2s ease;
    }

    #workspaces button:hover {
      color: #cdd6f4;
      background: rgba(69, 71, 90, 0.55);
    }

    #workspaces button.active {
      color: #1e1e2e;
      background: #89b4fa;
    }

    #workspaces button.urgent {
      background: #f38ba8;
      color: #1e1e2e;
    }

    #taskbar button {
      padding: 3px 7px;
      margin: 0 2px;

      border-radius: 9px;
      background: transparent;
    }

    #taskbar button:hover {
      background: rgba(69, 71, 90, 0.6);
    }

    #taskbar button.active {
      background: rgba(137, 180, 250, 0.18);
    }

    /* ─────────────────────────────────────
       CENTER — MUSIC
       ───────────────────────────────────── */

    #mpris {
      margin-top: 5px;

      padding: 7px 20px;

      min-width: 320px;

      background: rgba(30, 30, 46, 0.97);
      border: 1px solid rgba(137, 180, 250, 0.35);
      border-radius: 15px;

      color: #cdd6f4;

      font-size: 13px;
      font-weight: 600;

      box-shadow:
        0 4px 18px rgba(0, 0, 0, 0.25);
    }

    #mpris:hover {
      background: rgba(49, 50, 68, 0.98);
      border-color: rgba(137, 180, 250, 0.65);
    }

    /* ─────────────────────────────────────
       RIGHT SIDE
       ───────────────────────────────────── */

    #network,
    #bluetooth,
    #pulseaudio,
    #cpu,
    #memory,
    #language,
    #clock {

      background: rgba(30, 30, 46, 0.94);

      border: 1px solid rgba(108, 112, 134, 0.35);
      border-radius: 12px;

      margin-top: 6px;
      margin-left: 4px;

      padding: 6px 11px;
    }

    #network {
      color: #89b4fa;
    }

    #bluetooth {
      color: #74c7ec;
    }

    #pulseaudio {
      color: #cba6f7;
    }

    #cpu {
      color: #f9e2af;
    }

    #memory {
      color: #a6e3a1;
    }

    #language {
      color: #fab387;
    }

    #clock {
      margin-right: 4px;

      color: #f5c2e7;

      padding-left: 13px;
      padding-right: 13px;
    }

    #network:hover,
    #bluetooth:hover,
    #pulseaudio:hover,
    #cpu:hover,
    #memory:hover,
    #language:hover,
    #clock:hover {

      background: rgba(49, 50, 68, 0.98);
      border-color: rgba(108, 112, 134, 0.7);
    }

    /* ─────────────────────────────────────
       STATES
       ───────────────────────────────────── */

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
    #memory.warning {
      color: #f9e2af;
    }

    #cpu.critical,
    #memory.critical {
      color: #f38ba8;
    }
  '';
}