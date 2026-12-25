{ pkgs, ... }:

let
  reload = ''
    ${pkgs.procps}/bin/pkill -USR2 -u "$USER" -x 'waybar|[.]waybar-wrapped' || true
  '';
  # Both profiles are narrow enough for a scaled laptop display. Waybar
  # assigns the appropriate profile every time an output appears.
  common = {
    layer = "top";
    position = "top";
    height = 38;
    margin-top = 6;
    margin-left = 10;
    margin-right = 10;
    margin-bottom = 3;
    spacing = 6;
    fixed-center = true;
    reload_style_on_change = true;

    modules-left = [ "custom/launcher" "hyprland/workspaces" ];
    modules-center = [ "clock" ];
    modules-right = [
      "group/telemetry"
      "group/status"
      "tray"
      "custom/notifications"
      "custom/power"
    ];

    "custom/launcher" = {
      format = "";
      tooltip-format = "Launch applications · Super+Space\nRight click: quick settings";
      on-click = "fuzzel";
      on-click-right = "goyda-controls";
    };
    "hyprland/workspaces" = {
      all-outputs = false;
      show-special = true;
      special-visible-only = true;
      sort-by = "id";
      format = "{name}";
      max-length = 6;
      on-click = "activate";
    };
    "hyprland/window" = {
      format = "{}";
      separate-outputs = true;
      max-length = 26;
      rewrite = { "^$" = ""; };
    };
    clock = {
      format = "{:%H:%M · %a %d}";
      format-alt = "{:%d.%m.%Y}";
      tooltip-format = "<big>{:%A, %d %B %Y}</big>\n<tt>{calendar}</tt>";
    };
    "group/telemetry" = {
      orientation = "inherit";
      drawer = {
        transition-duration = 180;
        transition-left-to-right = false;
        children-class = "telemetry-child";
      };
      modules = [ "custom/telemetry" "cpu" "memory" "mpris" ];
    };
    "custom/telemetry" = {
      format = "󰓅";
      tooltip-format = "Hover for system load and media\nClick: system monitor";
      on-click = "kitty -e btop";
    };
    cpu = {
      format = "󰍛 {usage}%";
      interval = 3;
      on-click = "kitty -e btop";
    };
    memory = {
      format = "󰘚 {percentage}%";
      interval = 5;
      tooltip-format = "{used:0.1f} / {total:0.1f} GiB";
      on-click = "kitty -e btop";
    };
    mpris = {
      format = "󰎆";
      format-paused = "󰏤";
      tooltip-format = "{artist} — {title}\n{player}";
      on-click = "playerctl play-pause";
      on-click-middle = "playerctl next";
      on-click-right = "playerctl previous";
    };
    "group/status" = {
      orientation = "inherit";
      modules = [
        "idle_inhibitor" "bluetooth" "network" "pulseaudio"
        "battery" "hyprland/language"
      ];
    };
    idle_inhibitor = {
      format = "{icon}";
      format-icons = { activated = "󰅶"; deactivated = "󰾪"; };
      tooltip-format-activated = "Keep displays awake";
      tooltip-format-deactivated = "Automatic idle lock enabled";
    };
    bluetooth = {
      format = "󰂯";
      format-connected = "󰂱";
      format-disabled = "";
      format-off = "󰂲";
      tooltip-format = "{status}\n{device_enumerate}";
      on-click = "blueman-manager";
    };
    network = {
      format-wifi = "󰖩";
      format-ethernet = "󰈀";
      format-disconnected = "󰖪";
      tooltip-format = "{ifname} · {ipaddr}\n↓ {bandwidthDownBytes}  ↑ {bandwidthUpBytes}";
      tooltip-format-wifi = "{essid} · {signalStrength}%\n{ipaddr}\n↓ {bandwidthDownBytes}  ↑ {bandwidthUpBytes}";
      tooltip-format-disconnected = "No network connection";
      interval = 3;
      on-click = "nm-connection-editor";
    };
    pulseaudio = {
      format = "{icon} {volume}%";
      format-muted = "󰖁";
      format-icons.default = [ "󰕿" "󰖀" "󰕾" ];
      scroll-step = 5;
      max-volume = 100;
      on-click = "pavucontrol";
      on-click-right = "wpctl set-mute @DEFAULT_AUDIO_SINK@ toggle";
      tooltip-format = "{desc}\nVolume: {volume}%";
    };
    battery = {
      format = "{icon} {capacity}%";
      format-charging = "󰂄 {capacity}%";
      format-plugged = "󰂄 {capacity}%";
      format-full = "󰁹 {capacity}%";
      format-icons = [ "󰂎" "󰁺" "󰁻" "󰁼" "󰁽" "󰁾" "󰁿" "󰂀" "󰂁" "󰂂" "󰁹" ];
      states = { warning = 30; critical = 15; };
      tooltip-format = "{capacity}% · {status}\n{timeTo}";
    };
    "hyprland/language" = {
      format = "{}";
      format-en = "EN";
      format-ru = "RU";
      on-click = "hyprctl switchxkblayout all next";
    };
    tray = { icon-size = 15; spacing = 6; };
    "custom/notifications" = {
      format = "{icon}";
      format-icons = {
        notification = "󰂚";
        none = "󰂜";
        dnd-notification = "󰂛";
        dnd-none = "󰪑";
        inhibited-notification = "󰂛";
        inhibited-none = "󰪑";
        dnd-inhibited-notification = "󰂛";
        dnd-inhibited-none = "󰪑";
      };
      return-type = "json";
      exec = "swaync-client -swb";
      on-click = "swaync-client -t";
      on-click-right = "swaync-client -d";
      escape = true;
    };
    "custom/power" = {
      format = "󰐥";
      tooltip-format = "Session and power";
      on-click = "goyda-power";
    };
  };

  # Only the larger profile includes the continuously changing window title.
  wide = common // {
    name = "goyda-wide";
    output-dimensions = "width > 1599";
    modules-left = common.modules-left ++ [ "hyprland/window" ];
    mpris = common.mpris // { format = "󰎆 {title}"; max-length = 24; };
  };
  compact = common // {
    name = "goyda-compact";
    output-dimensions = "width < 1600";
    clock = common.clock // { format = "{:%H:%M}"; };
  };
in {
  programs.waybar.enable = true;
  programs.waybar.package = pkgs.waybar;

  # Pass through the fully defined JSON, including newer Waybar options.
  xdg.configFile."waybar/config".text = builtins.toJSON [ wide compact ];
  xdg.configFile."waybar/config".onChange = reload;
  xdg.configFile."waybar/style.css".source = ./style.css;
  xdg.configFile."waybar/style.css".onChange = reload;
}
