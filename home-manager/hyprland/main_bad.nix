{ pkgs, ... }:

{
  wayland.windowManager.hyprland = {
    enable = true;
    systemd.enable = false;
    configType = "lua";
  };

  xdg.configFile."hypr/hyprland.lua".text = ''
    ---------------------------------------------------------------------------
    -- GOYDA OS — HYPRLAND LUA CONFIG
    ---------------------------------------------------------------------------

    local mainMod = "SUPER"
    local terminal = "kitty"
    local fileManager = "nautilus"
    local menu = "anyrun"
    local editor = "code"
    local browser = "firefox"


    ---------------------------------------------------------------------------
    -- ENVIRONMENT
    ---------------------------------------------------------------------------

    hl.env("NIXOS_OZONE_WL", "1")
    hl.env("XDG_CURRENT_DESKTOP", "Hyprland")
    hl.env("XDG_SESSION_TYPE", "wayland")
    hl.env("XDG_SESSION_DESKTOP", "Hyprland")
    hl.env("QT_QPA_PLATFORM", "wayland")
    hl.env(
      "XDG_SCREENSHOTS_DIR",
      os.getenv("HOME") .. "/Pictures/Screenshots"
    )

    hl.env("XCURSOR_THEME", "Catppuccin-Macchiato-Dark-Cursors")
    hl.env("XCURSOR_SIZE", "24")


    ---------------------------------------------------------------------------
    -- MONITORS
    ---------------------------------------------------------------------------

    hl.monitor({
      output = "HDMI-A-2",
      mode = "1920x1080",
      position = "0x0",
      scale = 1,
    })

    hl.monitor({
      output = "HDMI-A-1",
      mode = "1920x1080",
      position = "1920x0",
      scale = 1,
    })

    hl.monitor({
      output = "HDMI-A-1",
      addreserved = {
        top = 50,
        bottom = 0,
        left = 0,
        right = 0,
      },
    })


    ---------------------------------------------------------------------------
    -- INPUT
    ---------------------------------------------------------------------------

    hl.config({
      input = {
        kb_layout = "us,ru",
        kb_options = "grp:alt_shift_toggle",

        follow_mouse = 1,
        natural_scroll = false,

        touchpad = {
          disable_while_typing = true,
          tap_to_click = true,
          natural_scroll = true,
        },
      },
    })


    ---------------------------------------------------------------------------
    -- GENERAL
    ---------------------------------------------------------------------------

    hl.config({
      general = {
        gaps_in = 7,
        gaps_out = 15,
        gaps_workspaces = 50,

        border_size = 1,
        resize_on_border = true,

        allow_tearing = false,

        ["col.active_border"] =
          "rgba(5e81acff) rgba(88c0d0ff) 45deg",

        ["col.inactive_border"] =
          "rgba(3b4252aa)",

        layout = "master",
      },
    })


    ---------------------------------------------------------------------------
    -- ANIMATIONS
    ---------------------------------------------------------------------------

    hl.config({
      animations = {
        enabled = true,

        bezier = {
          "myBezier, 0.05, 0.9, 0.1, 1.05",
        },

        animation = {
          "windows, 1, 7, myBezier",
          "windowsOut, 1, 7, default, popin 80%",
          "border, 1, 10, default",
          "fade, 1, 7, default",
          "workspaces, 1, 6, default",
        },
      },
    })


    ---------------------------------------------------------------------------
    -- DECORATION
    ---------------------------------------------------------------------------

    hl.config({
      decoration = {
        rounding = 15,

        blur = {
          enabled = true,
          size = 6,
          passes = 3,
        },

        active_opacity = 1.0,
        inactive_opacity = 0.8,

        dim_inactive = false,
        dim_strength = 0.1,
        dim_special = 0,

        shadow = {
          enabled = true,
          range = 4,
          render_power = 3,
          color = "rgba(1a1a1aee)",
        },
      },
    })


    ---------------------------------------------------------------------------
    -- STARTUP
    ---------------------------------------------------------------------------

    hl.on("hyprland.start", function()

      hl.exec("waybar")
      hl.exec("nm-applet")
      hl.exec("kitty")
      hl.exec("hyprpaper")
      hl.exec("hyprpanel")

      hl.exec("[workspace 3 silent] firefox")
      hl.exec("[workspace 4 silent] telegram-desktop")

      hl.exec("nwg-dock-hyprland -p bottom")

    end)


    ---------------------------------------------------------------------------
    -- BASIC BINDS
    ---------------------------------------------------------------------------

    hl.bind(
      mainMod .. " + Q",
      hl.dsp.exec_cmd(terminal)
    )

    hl.bind(
      mainMod .. " + T",
      hl.dsp.exec_cmd(fileManager)
    )

    hl.bind(
      mainMod .. " + TAB",
      hl.dsp.exec_cmd(menu)
    )

    hl.bind(
      mainMod .. " + E",
      hl.dsp.exec_cmd(editor)
    )

    hl.bind(
      mainMod .. " + Return",
      hl.dsp.exec_cmd(terminal)
    )

    hl.bind(
      mainMod .. " + B",
      hl.dsp.exec_cmd(browser)
    )


    ---------------------------------------------------------------------------
    -- WINDOW CONTROL
    ---------------------------------------------------------------------------

    hl.bind(
      mainMod .. " + C",
      hl.dsp.window.kill()
    )

    hl.bind(
      mainMod .. " + F",
      hl.dsp.window.fullscreen()
    )

    hl.bind(
      mainMod .. " + V",
      hl.dsp.window.float({ action = "toggle" })
    )

    hl.bind(
      mainMod .. " + M",
      hl.dsp.exit()
    )


    ---------------------------------------------------------------------------
    -- LAYOUT
    ---------------------------------------------------------------------------

    hl.bind(
      mainMod .. " + P",
      hl.dsp.layout("pseudo")
    )

    hl.bind(
      mainMod .. " + J",
      hl.dsp.layout("togglesplit")
    )


    ---------------------------------------------------------------------------
    -- HYPRLOCK / DOCK / PICKER
    ---------------------------------------------------------------------------

    hl.bind(
      mainMod .. " + SHIFT + L",
      hl.dsp.exec_cmd("hyprlock")
    )

    hl.bind(
      mainMod .. " + SHIFT + W",
      hl.dsp.exec_cmd("nwg-dock-hyprland")
    )

    hl.bind(
      mainMod .. " + SHIFT + P",
      hl.dsp.exec_cmd("hyprpicker")
    )


    ---------------------------------------------------------------------------
    -- SCREENSHOTS
    ---------------------------------------------------------------------------

    hl.bind(
      mainMod .. " + S",
      hl.dsp.exec_cmd(
        "grim ~/Pictures/screenshot-$(date +%Y-%m-%d_%H-%M-%S).png"
      )
    )

    hl.bind(
      mainMod .. " + SHIFT + S",
      hl.dsp.exec_cmd(
        "grim -g \"$(slurp)\" ~/Pictures/screenshot-$(date +%Y-%m-%d_%H-%M-%S).png"
      )
    )


    ---------------------------------------------------------------------------
    -- FOCUS
    ---------------------------------------------------------------------------

    hl.bind(
      mainMod .. " + LEFT",
      hl.dsp.window.focus("l")
    )

    hl.bind(
      mainMod .. " + RIGHT",
      hl.dsp.window.focus("r")
    )

    hl.bind(
      mainMod .. " + UP",
      hl.dsp.window.focus("u")
    )

    hl.bind(
      mainMod .. " + DOWN",
      hl.dsp.window.focus("d")
    )


    ---------------------------------------------------------------------------
    -- MOVE WINDOWS
    ---------------------------------------------------------------------------

    hl.bind(
      mainMod .. " + SHIFT + LEFT",
      hl.dsp.window.move("l")
    )

    hl.bind(
      mainMod .. " + SHIFT + RIGHT",
      hl.dsp.window.move("r")
    )

    hl.bind(
      mainMod .. " + SHIFT + UP",
      hl.dsp.window.move("u")
    )

    hl.bind(
      mainMod .. " + SHIFT + DOWN",
      hl.dsp.window.move("d")
    )


    ---------------------------------------------------------------------------
    -- RESIZE
    ---------------------------------------------------------------------------

    hl.bind(
      mainMod .. " + CTRL + LEFT",
      hl.dsp.window.resize({
        x = -60,
        y = 0,
      })
    )

    hl.bind(
      mainMod .. " + CTRL + RIGHT",
      hl.dsp.window.resize({
        x = 60,
        y = 0,
      })
    )

    hl.bind(
      mainMod .. " + CTRL + UP",
      hl.dsp.window.resize({
        x = 0,
        y = -60,
      })
    )

    hl.bind(
      mainMod .. " + CTRL + DOWN",
      hl.dsp.window.resize({
        x = 0,
        y = 60,
      })
    )


    ---------------------------------------------------------------------------
    -- WORKSPACES
    ---------------------------------------------------------------------------

    for i = 1, 9 do

      hl.bind(
        mainMod .. " + " .. i,
        hl.dsp.workspace(i)
      )

      hl.bind(
        mainMod .. " + SHIFT + " .. i,
        hl.dsp.move_to_workspace({
          workspace = i,
          silent = true,
        })
      )

    end


    -- Workspace 10 is bound to 0

    hl.bind(
      mainMod .. " + 0",
      hl.dsp.workspace(10)
    )

    hl.bind(
      mainMod .. " + SHIFT + 0",
      hl.dsp.move_to_workspace({
        workspace = 10,
        silent = true,
      })
    )


    ---------------------------------------------------------------------------
    -- SPECIAL WORKSPACE / SCRATCHPAD
    ---------------------------------------------------------------------------

    hl.bind(
      mainMod .. " + A",
      hl.dsp.workspace("special:magic")
    )

    hl.bind(
      mainMod .. " + SHIFT + A",
      hl.dsp.move_to_workspace({
        workspace = "special:magic",
      })
    )


    ---------------------------------------------------------------------------
    -- MOUSE
    ---------------------------------------------------------------------------

    hl.bind(
      mainMod .. " + mouse:272",
      hl.dsp.window.move()
    )

    hl.bind(
      mainMod .. " + mouse:273",
      hl.dsp.window.resize()
    )
  '';
}