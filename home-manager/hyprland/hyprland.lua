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
bind("Tab", hl.dsp.window.cycle_next())
run("R", "wofi --show drun") -- emergency launcher
run("E", "code")
run("B", "firefox")
run("SHIFT + L", "hyprlock")
run("SHIFT + P", "hyprpicker --autocopy")
run("SPACE", "fuzzel")
run("SHIFT + V", "goyda-clipboard")
run("N", "swaync-client -t")
run("D", "goyda-controls")
run("W", "goyda-orbit wallpapers")
run("G", "goyda-orbit telemetry")
run("H", "kitty --class goyda-keys goyda-keys")
bind("C", hl.dsp.window.close())
bind("F", hl.dsp.window.fullscreen({ action = "toggle", mode = "fullscreen" }))
bind("V", hl.dsp.window.float({ action = "toggle" }))
run("M", "goyda-power")

run("S", "goyda-screenshot full")
run("SHIFT + S", "goyda-screenshot area")
hl.bind("Print", hl.dsp.exec_cmd("goyda-screenshot area"))

for _, direction in ipairs({"left", "right", "up", "down"}) do
    bind(direction, hl.dsp.focus({ direction = direction }))
    bind("SHIFT + " .. direction, hl.dsp.window.swap({ direction = direction }))
end
-- Monitor directions follow the actual screen arrangement, including docks.
for _, direction in ipairs({"left", "right", "up", "down"}) do
    bind("ALT + " .. direction, hl.dsp.focus({ monitor = direction }))
    bind("ALT + SHIFT + " .. direction, hl.dsp.window.move({ monitor = direction }))
end
bind("mouse_down", hl.dsp.focus({ workspace = "e+1" }))
bind("mouse_up", hl.dsp.focus({ workspace = "e-1" }))
hl.gesture({ fingers = 3, direction = "horizontal", action = "workspace" })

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
hl.bind("XF86AudioMicMute", hl.dsp.exec_cmd("wpctl set-mute @DEFAULT_AUDIO_SOURCE@ toggle"), { locked = true })
hl.bind("XF86AudioPlay", hl.dsp.exec_cmd("playerctl play-pause"), { locked = true })
hl.bind("XF86AudioNext", hl.dsp.exec_cmd("playerctl next"), { locked = true })
hl.bind("XF86AudioPrev", hl.dsp.exec_cmd("playerctl previous"), { locked = true })
hl.bind("XF86MonBrightnessUp", hl.dsp.exec_cmd("brightnessctl -c backlight set 5%+"), { locked = true, repeating = true })
hl.bind("XF86MonBrightnessDown", hl.dsp.exec_cmd("brightnessctl -c backlight -n 1 set 5%-"), { locked = true, repeating = true })

-- The host may supply further EDID-specific rules. Unfamiliar displays and
-- built-in laptop panels use their preferred mode and automatic DPI scaling.
hl.monitor({ output = "", mode = "preferred", position = "auto", scale = "auto" })
-- Don't force QT_QPA_PLATFORM globally: bundled Qt apps may need XCB.

hl.on("hyprland.start", function()
    hl.exec_cmd("waybar")
    hl.exec_cmd("nm-applet")
    hl.exec_cmd('hyprctl setcursor "$XCURSOR_THEME" "$XCURSOR_SIZE"')
    hl.exec_cmd("systemctl --user import-environment WAYLAND_DISPLAY XDG_CURRENT_DESKTOP HYPRLAND_INSTANCE_SIGNATURE && systemctl --user start hyprpolkitagent.service")
    -- Heavy apps are launched manually (Super+B / Fuzzel).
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
        gaps_in = 5,
        gaps_out = 10,
        gaps_workspaces = 16,
        border_size = 2,
        resize_on_border = true,
        allow_tearing = false,
        col = {
            active_border = { colors = { "rgba(94e2d5ff)", "rgba(b4befeff)", "rgba(cba6f7ff)" }, angle = 45 },
            inactive_border = "rgba(41445cbb)",
        },
        layout = "master",
    },
    master = { new_status = "master", mfact = 0.58 },
    cursor = { enable_hyprcursor = true, sync_gsettings_theme = true },
    misc = { disable_hyprland_logo = true, disable_splash_rendering = true, mouse_move_focuses_monitor = true },
    decoration = {
        rounding = 12,
        active_opacity = 1.0,
        inactive_opacity = 1.0,
        blur = { enabled = true, size = 5, passes = 2 },
        dim_inactive = false,
        dim_strength = 0.1,
        dim_special = 0,
        shadow = { enabled = true, range = 18, render_power = 3, color = "rgba(11111baa)" },
    },
    animations = { enabled = true },
})

hl.curve("goydaBezier", { type = "bezier", points = { {0.05, 0.9}, {0.1, 1.05} } })
hl.animation({ leaf = "windows", enabled = true, speed = 4, bezier = "goydaBezier" })
hl.animation({ leaf = "windowsOut", enabled = true, speed = 3, bezier = "default", style = "popin 85%" })
hl.animation({ leaf = "border", enabled = true, speed = 5, bezier = "default" })
hl.animation({ leaf = "fade", enabled = true, speed = 4, bezier = "default" })
hl.animation({ leaf = "workspaces", enabled = true, speed = 4, bezier = "default", style = "slide" })

hl.window_rule({
    name = "fix-xwayland-popups",
    match = { class = "^$", title = "^$", xwayland = true, float = true, fullscreen = false, pin = false },
    no_focus = true,
})
hl.window_rule({ name = "suppress-maximize", match = { class = ".*" }, suppress_event = "maximize" })
hl.window_rule({ name = "settings-dialogs", match = { class = "(kvantummanager|qt5ct|qt6ct|blueman-manager)" }, float = true })
hl.window_rule({ name = "quick-settings", match = { class = "^(goyda-keys|org.pulseaudio.pavucontrol|pavucontrol|nm-connection-editor)$" }, float = true, center = true })
hl.window_rule({ name = "orbit-panels", match = { class = "^org\\.goyda\\.Orbit\\.(Controls|Telemetry|Wallpapers)$" }, float = true, center = true })
hl.window_rule({ name = "imv-floating", match = { class = "^imv$" }, float = true })
hl.layer_rule({ name = "panel-glass", match = { namespace = "^goyda-(wide|compact)$" }, blur = true, ignore_alpha = 0.3 })
