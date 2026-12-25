-- GoydaOS: Hyprland >= 0.57 (hyprland.conf is no longer read).
-- Essential binds come first, then startup and optional cosmetic settings.
local mod = "SUPER"
local function bind(key, action, flags)
    hl.bind(mod .. " + " .. key, action, flags or {})
end
local function run(key, command)
    bind(key, hl.dsp.exec_cmd(command))
end

run("Q", "kitty")
run("Return", "kitty")
run("T", "nautilus")
run("Tab", "anyrun")
run("R", "wofi --show drun") -- alternative launcher
run("E", "code")
run("B", "firefox")
run("SHIFT + L", "hyprlock")
run("SHIFT + P", "hyprpicker")
bind("C", hl.dsp.window.close())
bind("F", hl.dsp.window.fullscreen({ action = "toggle", mode = "fullscreen" }))
bind("V", hl.dsp.window.float({ action = "toggle" }))
bind("M", hl.dsp.exit())

run("S", [[mkdir -p "$HOME/Pictures/Screenshots" && grim "$HOME/Pictures/Screenshots/screenshot-$(date +%Y-%m-%d_%H-%M-%S).png"]])
run("SHIFT + S", [[mkdir -p "$HOME/Pictures/Screenshots" && region=$(slurp) && grim -g "$region" "$HOME/Pictures/Screenshots/screenshot-$(date +%Y-%m-%d_%H-%M-%S).png"]])

for _, direction in ipairs({"left", "right", "up", "down"}) do
    bind(direction, hl.dsp.focus({ direction = direction }))
    bind("SHIFT + " .. direction, hl.dsp.window.swap({ direction = direction }))
end

local resize = { left = {-60, 0}, right = {60, 0}, up = {0, -60}, down = {0, 60} }
for direction, offset in pairs(resize) do
    bind("CTRL + " .. direction,
        hl.dsp.window.resize({ x = offset[1], y = offset[2], relative = true }),
        { repeating = true })
end

for i = 1, 10 do
    local key = tostring(i % 10)
    bind(key, hl.dsp.focus({ workspace = i }))
    bind("SHIFT + " .. key, hl.dsp.window.move({ workspace = i, follow = false }))
end
bind("A", hl.dsp.workspace.toggle_special("magic"))
bind("SHIFT + A", hl.dsp.window.move({ workspace = "special:magic", follow = false }))
bind("mouse:272", hl.dsp.window.drag(), { mouse = true })
bind("mouse:273", hl.dsp.window.resize(), { mouse = true })

-- Master is the selected layout; J/togglesplit was dwindle-specific.
bind("P", hl.dsp.window.pseudo())

hl.bind("XF86AudioRaiseVolume", hl.dsp.exec_cmd("wpctl set-volume -l 1 @DEFAULT_AUDIO_SINK@ 5%+"), { locked = true, repeating = true })
hl.bind("XF86AudioLowerVolume", hl.dsp.exec_cmd("wpctl set-volume @DEFAULT_AUDIO_SINK@ 5%-"), { locked = true, repeating = true })
hl.bind("XF86AudioMute", hl.dsp.exec_cmd("wpctl set-mute @DEFAULT_AUDIO_SINK@ toggle"), { locked = true })
hl.bind("XF86MonBrightnessUp", hl.dsp.exec_cmd("brightnessctl set 5%+"), { locked = true, repeating = true })
hl.bind("XF86MonBrightnessDown", hl.dsp.exec_cmd("brightnessctl set 5%-"), { locked = true, repeating = true })

-- Use each monitor's preferred mode and provide a fallback for other displays.
hl.monitor({ output = "", mode = "preferred", position = "auto", scale = 1 })
hl.monitor({ output = "HDMI-A-2", mode = "preferred", position = "0x0", scale = 1 })
hl.monitor({ output = "HDMI-A-1", mode = "preferred", position = "1920x0", scale = 1 })

hl.env("XCURSOR_SIZE", "24")
hl.env("HYPRCURSOR_SIZE", "24")
hl.env("XCURSOR_THEME", "Catppuccin-Macchiato-Dark-Cursors")
-- Don't force QT_QPA_PLATFORM globally: bundled Qt apps may need XCB.

hl.on("hyprland.start", function()
    hl.exec_cmd("waybar")
    hl.exec_cmd("nm-applet")
    hl.exec_cmd("hyprpaper")
    hl.exec_cmd("systemctl --user import-environment WAYLAND_DISPLAY XDG_CURRENT_DESKTOP HYPRLAND_INSTANCE_SIGNATURE && systemctl --user start hyprpolkitagent.service")
    hl.exec_cmd("kitty")
    -- Heavy apps are launched manually (Super+B / AnyRun).
end)

hl.config({
    input = {
        kb_layout = "us,ru",
        kb_options = "grp:alt_shift_toggle",
        follow_mouse = 1,
        natural_scroll = false,
        touchpad = { disable_while_typing = true, tap_to_click = true, natural_scroll = true },
    },
    general = {
        gaps_in = 7,
        gaps_out = 15,
        gaps_workspaces = 50,
        border_size = 1,
        resize_on_border = true,
        allow_tearing = false,
        col = {
            active_border = { colors = { "rgba(5e81acff)", "rgba(88c0d0ff)" }, angle = 45 },
            inactive_border = "rgba(3b4252aa)",
        },
        layout = "master",
    },
    master = { new_status = "master" },
    decoration = {
        rounding = 15,
        active_opacity = 1.0,
        inactive_opacity = 0.87,
        blur = { enabled = true, size = 6, passes = 3 },
        dim_inactive = false,
        dim_strength = 0.1,
        dim_special = 0,
        shadow = { enabled = true, range = 4, render_power = 3, color = "rgba(1a1a1aee)" },
    },
    animations = { enabled = true },
})

hl.curve("goydaBezier", { type = "bezier", points = { {0.05, 0.9}, {0.1, 1.05} } })
hl.animation({ leaf = "windows", enabled = true, speed = 7, bezier = "goydaBezier" })
hl.animation({ leaf = "windowsOut", enabled = true, speed = 7, bezier = "default", style = "popin 80%" })
hl.animation({ leaf = "border", enabled = true, speed = 10, bezier = "default" })
hl.animation({ leaf = "fade", enabled = true, speed = 7, bezier = "default" })
hl.animation({ leaf = "workspaces", enabled = true, speed = 6, bezier = "default" })

hl.window_rule({
    name = "fix-xwayland-popups",
    match = { class = "^$", title = "^$", xwayland = true, float = true, fullscreen = false, pin = false },
    no_focus = true,
})
hl.window_rule({ name = "suppress-maximize", match = { class = ".*" }, suppress_event = "maximize" })
hl.window_rule({ name = "settings-dialogs", match = { class = "(kvantummanager|qt5ct|qt6ct|blueman-manager)" }, float = true })
hl.window_rule({ name = "kitty-floating", match = { class = "^kitty$" }, float = true, center = true })
hl.window_rule({ name = "imv-floating", match = { class = "^imv$" }, float = true })
hl.window_rule({ name = "nautilus-opacity", match = { class = "^org\\.gnome\\.Nautilus$" }, opacity = "0.8" })
