{ config, lib, pkgs, ... }:

let
  clipboard = pkgs.writeShellApplication {
    name = "goyda-clipboard";
    runtimeInputs = with pkgs; [ cliphist fuzzel wl-clipboard ];
    text = ''
      selection=$(cliphist list | fuzzel --dmenu --prompt "Clipboard › " --lines 12) || exit 0
      [[ -n "$selection" ]] || exit 0
      printf '%s\n' "$selection" | cliphist decode | wl-copy
    '';
  };

  screenshot = pkgs.writeShellApplication {
    name = "goyda-screenshot";
    runtimeInputs = with pkgs; [ grim slurp wl-clipboard libnotify coreutils ];
    text = ''
      args=()
      case "''${1:-area}" in
        full) ;;
        area)
          region=$(slurp) || exit 0
          [[ -n "$region" ]] || exit 0
          args=(-g "$region")
          ;;
        *) exit 2 ;;
      esac

      dir="$HOME/Pictures/Screenshots"
      mkdir -p "$dir"
      file="$dir/screenshot-$(date +%Y-%m-%d_%H-%M-%S_%N).png"
      grim "''${args[@]}" "$file"
      wl-copy --type image/png < "$file"
      notify-send -a GoydaOS "Screenshot saved" "$file"
    '';
  };

  power = pkgs.writeShellApplication {
    name = "goyda-power";
    runtimeInputs = with pkgs; [ fuzzel systemd hyprlock ];
    text = ''
      action=$(printf '%s\n' Lock Suspend Logout Restart Shutdown |
        fuzzel --dmenu --prompt "Session › " --lines 5) || exit 0
      case "$action" in
        Lock) exec hyprlock ;;
        Suspend|Logout|Restart|Shutdown)
          confirm=$(printf '%s\n' Cancel Confirm |
            fuzzel --dmenu --prompt "$action? " --lines 2) || exit 0
          [[ "$confirm" == Confirm ]] || exit 0
          ;;
        *) exit 0 ;;
      esac
      case "$action" in
        Suspend) systemctl suspend ;;
        Logout)
          if command -v hyprshutdown >/dev/null; then
            hyprshutdown
          else
            hyprctl dispatch 'hl.dsp.exit()'
          fi
          ;;
        Restart) systemctl reboot ;;
        Shutdown) systemctl poweroff ;;
      esac
    '';
  };

  controls = pkgs.writeShellApplication {
    name = "goyda-controls";
    runtimeInputs = with pkgs; [
      fuzzel kitty btop pavucontrol networkmanagerapplet blueman
      brightnessctl cliphist swaynotificationcenter
    ];
    text = ''
      actions=("Applications" "Clipboard" "Notifications" "Audio" "Network"
        "Bluetooth" "System monitor" "Displays" "Keyboard shortcuts" "Clear clipboard history" "Power")
      if compgen -G '/sys/class/backlight/*' >/dev/null; then
        actions+=("Brightness +" "Brightness -")
      fi
      choice=$(printf '%s\n' "''${actions[@]}" |
        fuzzel --dmenu --prompt "Orbit › " --lines 12) || exit 0
      case "$choice" in
        Applications) exec fuzzel ;;
        Clipboard) exec goyda-clipboard ;;
        Notifications) swaync-client -t ;;
        Audio) exec pavucontrol ;;
        Network) exec nm-connection-editor ;;
        Bluetooth) exec blueman-manager ;;
        "System monitor") exec kitty -e btop ;;
        Displays) exec kitty --hold hyprctl monitors ;;
        "Keyboard shortcuts") exec kitty --class goyda-keys goyda-keys ;;
        "Clear clipboard history")
          confirm=$(printf '%s\n' Cancel Clear |
            fuzzel --dmenu --prompt "Clear history? " --lines 2) || exit 0
          if [[ "$confirm" == Clear ]]; then cliphist wipe; fi
          ;;
        "Power") exec goyda-power ;;
        "Brightness +") brightnessctl -c backlight set 10%+ ;;
        "Brightness -") brightnessctl -c backlight -n 1 set 10%- ;;
      esac
    '';
  };

  keys = pkgs.writeShellApplication {
    name = "goyda-keys";
    runtimeInputs = [ pkgs.coreutils ];
    text = ''
      cat <<'KEYS'

      GOYDA ORBIT   /   SHORTCUTS
      ──────────────────────────────────────────────
      SUPER + Space       Applications
      SUPER + Tab / R     AnyRun / Wofi
      SUPER + Q / Enter   Terminal
      SUPER + T           Files
      SUPER + D           Quick settings
      SUPER + N           Notifications
      SUPER + Shift + V   Clipboard history
      SUPER + Shift + P   Color picker
      SUPER + S           Full screenshot + clipboard
      Print / Super+Shift+S  Area screenshot + clipboard
      SUPER + 1…0         Workspaces
      SUPER + Shift + 1…0 Move window to workspace
      SUPER + arrows      Focus window
      SUPER + Shift+arrow Swap windows
      SUPER + Alt+arrow   Focus monitor
      SUPER + Alt+Shift+arrow  Move window to monitor
      SUPER + A           Scratchpad
      SUPER + Shift + A   Send window to scratchpad
      SUPER + C / F / V   Close / fullscreen / float
      SUPER + Shift + L   Lock
      SUPER + M           Power menu
      ──────────────────────────────────────────────
      Three-finger horizontal swipe changes workspaces.

      KEYS
      read -r -p "Press Enter to close…" _
    '';
  };
in {
  home.packages = [ clipboard screenshot power controls keys ];

  programs.fuzzel = {
    enable = true;
    settings = {
      main = {
        font = "Noto Sans:size=12";
        terminal = "kitty";
        icons-enabled = true;
        icon-theme = "Papirus-Dark";
        layer = "overlay";
        width = 34;
        lines = 9;
        horizontal-pad = 18;
        vertical-pad = 12;
        inner-pad = 8;
        prompt = "Orbit › ";
      };
      colors = {
        background = "181825fa";
        text = "cdd6f4ff";
        prompt = "94e2d5ff";
        input = "cdd6f4ff";
        match = "94e2d5ff";
        selection = "313244ff";
        selection-text = "cdd6f4ff";
        selection-match = "b4befeff";
        border = "94e2d5ff";
      };
      border = { width = 2; radius = 14; };
    };
  };

  services.cliphist = {
    enable = true;
    allowImages = false;
    extraOptions = [ "-max-items" "80" "-max-dedupe-search" "10" ];
    systemdTargets = [ "hyprland-session.target" ];
  };
  systemd.user.services.cliphist.Service.ExecStart = lib.mkForce (
    "${pkgs.wl-clipboard}/bin/wl-paste --type text --watch "
    + "${pkgs.cliphist}/bin/cliphist ${lib.escapeShellArgs config.services.cliphist.extraOptions} store"
  );
  services.swaync = {
    enable = true;
    settings = {
      positionX = "right";
      positionY = "top";
      control-center-margin-top = 8;
      control-center-margin-right = 10;
      control-center-margin-bottom = 10;
      control-center-width = 350;
      notification-window-width = 350;
      timeout = 6;
      timeout-low = 4;
      widgets = [ "title" "dnd" "mpris" "notifications" ];
      widget-config = {
        title = { text = "Orbit · Notifications"; clear-all-button = true; button-text = "Clear"; };
        dnd = { text = "Do not disturb"; };
        mpris.autohide = true;
      };
    };
    style = ''
      @import url("${pkgs.swaynotificationcenter}/etc/xdg/swaync/style.css");
      * { font-family: "Noto Sans", sans-serif; font-size: 12px; }
      .control-center {
        background: #181825;
        color: #cdd6f4;
        border: 1px solid #94e2d5;
        border-radius: 14px;
        padding: 10px;
      }
      .notification {
        background: #1e1e2e;
        color: #cdd6f4;
        border: 1px solid #45475a;
        border-radius: 10px;
        margin: 4px;
      }
      .notification.critical { border-color: #f38ba8; }
      .notification-content { padding: 8px; }
      .summary, .body { color: #cdd6f4; }
      .time { color: #a6adc8; }
      .widget-title { color: #94e2d5; margin: 8px; }
      .widget-dnd { margin: 8px; }
      .widget-mpris { margin: 8px; }
      .widget-mpris-player { border-radius: 10px; background: #313244; }
      .control-center button { border-radius: 8px; }
    '';
  };
  # Xfce remains a selectable rescue session; in Hyprland its D-Bus activated
  # notification service must release the name before SwayNC starts.
  systemd.user.services.swaync = {
    Unit = {
      PartOf = lib.mkForce [ "hyprland-session.target" ];
      After = lib.mkForce [ "hyprland-session.target" "xfce4-notifyd.service" ];
      Conflicts = [ "xfce4-notifyd.service" ];
    };
    Install.WantedBy = lib.mkForce [ "hyprland-session.target" ];
  };

  # No automatic suspend; media applications or the panel's inhibitor can
  # prevent idle locking. Lock also before a user-requested sleep.
  services.hypridle = {
    enable = true;
    systemdTarget = "hyprland-session.target";
    settings = {
      general = {
        lock_cmd = "pidof hyprlock || hyprlock";
        before_sleep_cmd = "loginctl lock-session";
        after_sleep_cmd = "hyprctl dispatch 'hl.dsp.dpms({ action = \"on\" })'";
      };
      listener = [
        { timeout = 600; on-timeout = "loginctl lock-session"; }
        {
          timeout = 900;
          on-timeout = "hyprctl dispatch 'hl.dsp.dpms({ action = \"off\" })'";
          on-resume = "hyprctl dispatch 'hl.dsp.dpms({ action = \"on\" })'";
        }
      ];
    };
  };
}
