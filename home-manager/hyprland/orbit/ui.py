"""GTK4 panels used by Orbit. All actions use local commands and state."""

from collections import deque
import json
from pathlib import Path
import socket
import subprocess

import gi
gi.require_version("Gtk", "4.0")
gi.require_version("Gdk", "4.0")
gi.require_version("GdkPixbuf", "2.0")
from gi.repository import Gdk, GdkPixbuf, Gio, GLib, Gtk, Pango

import psutil
from PIL import Image, ImageOps

import telemetry
import wallpaper


MODES = {
    "controls": ("Быстрые настройки", 690, 600),
    "telemetry": ("Монитор системы", 720, 660),
    "wallpapers": ("Коллекция обоев", 820, 710),
}


def command_output(*args):
    try:
        result = subprocess.run(args, text=True, capture_output=True, timeout=2, check=True)
        return result.stdout.strip()
    except (OSError, subprocess.SubprocessError):
        return ""


def spawn(*args):
    subprocess.Popen(args, start_new_session=True, stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL)


def label(text="", css=None):
    widget = Gtk.Label(label=text, xalign=0)
    if css:
        widget.add_css_class(css)
    return widget


def box(spacing=8, vertical=True):
    return Gtk.Box(orientation=Gtk.Orientation.VERTICAL if vertical else Gtk.Orientation.HORIZONTAL,
                   spacing=spacing)


def button(text, action, css=None):
    widget = Gtk.Button(label=text)
    if css:
        widget.add_css_class(css)
    widget.connect("clicked", lambda _button: action())
    return widget


def flow(max_columns=3):
    grid = Gtk.FlowBox()
    grid.set_selection_mode(Gtk.SelectionMode.NONE)
    grid.set_activate_on_single_click(False)
    grid.set_homogeneous(True)
    grid.set_min_children_per_line(1)
    grid.set_max_children_per_line(max_columns)
    grid.set_column_spacing(9)
    grid.set_row_spacing(9)
    return grid


def action_tile(icon, title, detail, action):
    tile = Gtk.Button()
    tile.add_css_class("tile")
    tile.set_size_request(150, 76)
    content = box(4)
    content.append(label(icon, "tile-icon"))
    content.append(label(title, "tile-title"))
    description = label(detail, "muted")
    description.set_ellipsize(Pango.EllipsizeMode.END)
    content.append(description)
    tile.set_child(content)
    tile.connect("clicked", lambda _button: action())
    return tile


def monitor_size():
    try:
        monitors = json.loads(command_output("hyprctl", "-j", "monitors"))
        active = next((m for m in monitors if m.get("focused")), monitors[0])
        width, height = active["width"], active["height"]
        if active.get("transform", 0) % 2:
            width, height = height, width
        return int(width / active["scale"]), int(height / active["scale"])
    except (ValueError, KeyError, IndexError, TypeError, ZeroDivisionError):
        display = Gdk.Display.get_default()
        if display:
            monitors = display.get_monitors()
            if monitors.get_n_items():
                geometry = monitors.get_item(0).get_geometry()
                return geometry.width, geometry.height
        return 1024, 768


class Panel(Gtk.ApplicationWindow):
    def __init__(self, app, mode):
        super().__init__(application=app)
        title, width, height = MODES[mode]
        screen_width, screen_height = monitor_size()
        self.set_title(title)
        self.set_decorated(False)
        self.set_default_size(min(width, max(360, screen_width - 64)),
                              min(height, max(280, screen_height - 100)))
        self.add_css_class("orbit-window")

        frame = box(12)
        frame.add_css_class("orbit-shell")
        frame.set_margin_top(16)
        frame.set_margin_bottom(16)
        frame.set_margin_start(18)
        frame.set_margin_end(18)
        self.set_child(frame)

        header = box(4, vertical=False)
        header.add_css_class("header")
        title_box = box(3)
        title_box.set_hexpand(True)
        title_box.append(label(title, "heading"))
        self.subtitle = label(socket.gethostname(), "muted")
        title_box.append(self.subtitle)
        header.append(title_box)
        close = Gtk.Button.new_from_icon_name("window-close-symbolic")
        close.add_css_class("close")
        close.set_tooltip_text("Закрыть · Esc")
        close.connect("clicked", lambda _button: self.close())
        close.set_valign(Gtk.Align.START)
        header.append(close)
        frame.append(header)

        scroll = Gtk.ScrolledWindow()
        scroll.set_policy(Gtk.PolicyType.NEVER, Gtk.PolicyType.AUTOMATIC)
        scroll.set_vexpand(True)
        self.content = box(12)
        self.content.set_margin_end(4)
        scroll.set_child(self.content)
        frame.append(scroll)
        self.footer = label("", "muted")
        self.footer.set_wrap(True)
        frame.append(self.footer)

        controller = Gtk.EventControllerKey()
        controller.connect("key-pressed", self.key_pressed)
        self.add_controller(controller)

    def key_pressed(self, _controller, keyval, _keycode, _state):
        if keyval == Gdk.KEY_Escape:
            self.close()
            return True
        return False

    def launch(self, *args):
        try:
            spawn(*args)
        except OSError as error:
            self.footer.set_text(str(error))
            return
        self.close()

    def confirm(self, title, detail, callback):
        dialog = Gtk.AlertDialog(message=title, detail=detail)
        dialog.set_buttons(["Отмена", "Подтвердить"])
        dialog.set_cancel_button(0)
        dialog.set_default_button(0)

        def answered(_dialog, result):
            try:
                if dialog.choose_finish(result) == 1:
                    callback()
            except GLib.Error:
                pass

        dialog.choose(self, None, answered)


class Controls(Panel):
    def __init__(self, app):
        super().__init__(app, "controls")
        self.subtitle.set_text("Звук, устройства и рабочий стол")
        self.pending = {}
        self.sliders = box(9)
        self.content.append(self.sliders)
        self.add_audio()

        if list(Path("/sys/class/backlight").glob("*")):
            self.add_brightness()

        battery = psutil.sensors_battery()
        if battery:
            self.footer.set_text(f"Батарея {battery.percent:.0f}%")

        grid = flow()
        actions = [
            ("󰕾", "Звук", "Микшер и устройства", ("pavucontrol",)),
            ("󰖩", "Сеть", "Подключения", ("nm-connection-editor",)),
            ("󰂚", "Уведомления", "Центр уведомлений", ("swaync-client", "-t")),
            ("󰅌", "Буфер обмена", "История копирования", ("goyda-clipboard",)),
            ("󰸉", "Обои", "Коллекция", ("goyda-orbit", "wallpapers")),
            ("󰓅", "Монитор системы", "CPU, память, диск", ("goyda-orbit", "telemetry")),
            ("󰍹", "Дисплеи", "Режимы и масштаб", ("kitty", "--hold", "hyprctl", "monitors")),
            ("󰌌", "Клавиши", "Горячие клавиши", ("kitty", "--class", "goyda-keys", "goyda-keys")),
            ("󰐥", "Питание", "Блокировка и выход", ("goyda-power",)),
        ]
        if list(Path("/sys/class/bluetooth").glob("*")):
            actions.insert(2, ("󰂯", "Bluetooth", "Устройства", ("blueman-manager",)))
        for icon, title, detail, args in actions:
            grid.append(action_tile(icon, title, detail, lambda args=args: self.launch(*args)))
        self.content.append(grid)

        lower = box(8, vertical=False)
        self.quiet = button("Не беспокоить", self.toggle_dnd, "secondary")
        lower.append(self.quiet)
        lower.append(button("Очистить буфер", self.clear_clipboard, "secondary"))
        self.content.append(lower)
        self.refresh_dnd()

    def debounce(self, key, action):
        previous = self.pending.get(key)
        if previous:
            GLib.source_remove(previous)

        def apply():
            self.pending.pop(key, None)
            action()
            return GLib.SOURCE_REMOVE

        self.pending[key] = GLib.timeout_add(120, apply)

    def add_slider(self, title, end_label, initial, callback, toggle=None):
        row = box(10, vertical=False)
        row.add_css_class("slider-card")
        title_label = label(title, "tile-title")
        title_label.set_size_request(96, -1)
        row.append(title_label)
        slider = Gtk.Scale.new_with_range(Gtk.Orientation.HORIZONTAL, 0, 100, 1)
        slider.set_hexpand(True)
        slider.set_draw_value(False)
        slider.set_value(initial)
        value = label(end_label, "metric-value")
        value.set_size_request(46, -1)
        row.append(slider)
        row.append(value)
        if toggle:
            row.append(toggle)

        def changed(widget):
            current = int(widget.get_value())
            value.set_text(f"{current}%")
            self.debounce(title, lambda: callback(current))

        slider.connect("value-changed", changed)
        self.sliders.append(row)
        return slider, value

    def add_audio(self):
        data = command_output("wpctl", "get-volume", "@DEFAULT_AUDIO_SINK@")
        try:
            percent = min(100, round(float(data.split()[1]) * 100))
        except (IndexError, ValueError):
            return
        self.mute = button("󰖁" if "[MUTED]" in data else "󰕾", self.toggle_mute, "secondary")
        self.mute.set_tooltip_text("Отключить / включить звук")
        self.add_slider("Громкость", f"{percent}%", percent,
                        lambda val: command_output("wpctl", "set-volume", "-l", "1",
                                                   "@DEFAULT_AUDIO_SINK@", f"{val}%"),
                        self.mute)

    def toggle_mute(self):
        command_output("wpctl", "set-mute", "@DEFAULT_AUDIO_SINK@", "toggle")
        muted = "[MUTED]" in command_output("wpctl", "get-volume", "@DEFAULT_AUDIO_SINK@")
        self.mute.set_label("󰖁" if muted else "󰕾")

    def add_brightness(self):
        data = command_output("brightnessctl", "-c", "backlight", "-m")
        try:
            percent = int(data.split(",")[3].rstrip("%"))
        except (IndexError, ValueError):
            return
        self.add_slider("Яркость", f"{percent}%", percent,
                        lambda val: command_output("brightnessctl", "-c", "backlight", "-n", "1",
                                                   "set", f"{max(1, val)}%"))

    def refresh_dnd(self):
        enabled = command_output("swaync-client", "-D").lower() == "true"
        self.quiet.set_label("󰂛  Не беспокоить" if enabled else "󰂜  Уведомления включены")

    def toggle_dnd(self):
        command_output("swaync-client", "-d")
        self.refresh_dnd()

    def clear_clipboard(self):
        def clear():
            command_output("cliphist", "wipe")
            self.footer.set_text("История очищена")

        self.confirm("Очистить историю буфера?", "Сохранённые записи будут удалены.", clear)


class Telemetry(Panel):
    def __init__(self, app):
        super().__init__(app, "telemetry")
        self.sampler = telemetry.Sampler()
        self.histories = {name: deque(maxlen=24) for name in ("cpu", "memory", "disk")}
        self.metrics = {}
        grid = flow()
        for key, name, icon in (("cpu", "Процессор", "󰍛"),
                                ("memory", "Память", "󰘚"),
                                ("disk", "Диск /", "󰋊")):
            card = box(9)
            card.add_css_class("metric-card")
            card.set_size_request(155, 126)
            card.append(label(f"{icon}  {name}", "tile-title"))
            value = label("—", "metric-number")
            bar = Gtk.ProgressBar()
            bar.add_css_class(key)
            trend = label("", "sparkline")
            card.append(value)
            card.append(bar)
            card.append(trend)
            self.metrics[key] = (value, bar, trend)
            grid.append(card)
            card.get_parent().set_focusable(False)
        self.content.append(grid)

        self.network = label("Сеть", "network-line")
        self.network.add_css_class("metric-card")
        self.content.append(self.network)

        processes = box(7)
        processes.add_css_class("metric-card")
        processes.append(label("Активные процессы", "tile-title"))
        process_table = Gtk.Grid(column_spacing=16, row_spacing=5)
        process_table.add_css_class("process-table")
        for column, title in enumerate(("ПРОЦЕСС", "CPU", "RAM")):
            heading = label(title, "muted")
            if column:
                heading.set_xalign(1)
            process_table.attach(heading, column, 0, 1, 1)
        self.process_rows = []
        for row in range(1, 6):
            name = label()
            name.set_hexpand(True)
            name.set_ellipsize(Pango.EllipsizeMode.END)
            name.set_selectable(True)
            cpu, ram = label(), label()
            cpu.set_xalign(1)
            ram.set_xalign(1)
            for column, cell in enumerate((name, cpu, ram)):
                process_table.attach(cell, column, row, 1, 1)
            self.process_rows.append((name, cpu, ram))
        processes.append(process_table)
        self.content.append(processes)

        tools = flow(4)
        actions = [
            ("󰓅", "btop", "Процессы", ("kitty", "-e", "btop")),
            ("󰍛", "bottom", "Графики", ("kitty", "-e", "btm")),
            ("󰋊", "duf", "Диски", ("kitty", "--hold", "duf")),
            ("󰈙", "procs", "Таблица", ("kitty", "--hold", "procs")),
        ]
        for icon, title, detail, args in actions:
            tools.append(action_tile(icon, title, detail, lambda args=args: self.launch(*args)))
        self.content.append(tools)

        # Prime CPU counters, then take the first real sample before drawing
        # the process list and charts.
        telemetry.top_processes()
        self.timer = GLib.timeout_add(400, self.begin_refresh)
        self.connect("close-request", self.stop_refresh)

    def begin_refresh(self):
        self.refresh()
        self.timer = GLib.timeout_add_seconds(2, self.refresh)
        return GLib.SOURCE_REMOVE

    def stop_refresh(self, _window):
        GLib.source_remove(self.timer)
        return False

    def refresh(self):
        data = self.sampler.snapshot()
        for key, (value, bar, trend) in self.metrics.items():
            percent = data[key]
            value.set_text(f"{percent:.0f}%")
            bar.set_fraction(percent / 100)
            self.histories[key].append(percent)
            trend.set_text("".join("▁▂▃▄▅▆▇█"[min(7, int(p * 8 / 100))]
                                   for p in self.histories[key]))
        self.subtitle.set_text(f"{psutil.cpu_count(logical=True)} потоков · "
                               f"{data['memory_used']:.1f}/{data['memory_total']:.1f} GiB RAM")
        self.network.set_text(
            f"↓ {telemetry.format_bytes_per_second(data['download'])}    "
            f"↑ {telemetry.format_bytes_per_second(data['upload'])}"
        )
        active = telemetry.top_processes()
        for index, (name, cpu, ram) in enumerate(self.process_rows):
            if index < len(active):
                proc, cpu_value, ram_value = active[index]
                name.set_text(proc)
                cpu.set_text(f"{cpu_value:.1f}%")
                ram.set_text(f"{ram_value:.1f}%")
            else:
                for cell in (name, cpu, ram):
                    cell.set_text("—")
        temp = data["temperature"]
        thermal = f"  ·  Максимальная температура {temp:.0f} °C" if temp is not None else ""
        self.footer.set_text(f"Свободно {data['disk_free']:.1f} GiB на /{thermal}")
        return GLib.SOURCE_CONTINUE


class Wallpapers(Panel):
    def __init__(self, app):
        super().__init__(app, "wallpapers")
        self.selected = wallpaper.selection()
        self.tiles = []
        self.subtitle.set_text("Изображения применяются ко всем мониторам")
        bar = box(8, vertical=False)
        bar.append(button("󰈙  Добавить файл", self.choose_file, "secondary"))
        bar.append(button("󰜉  По умолчанию", lambda: self.apply(wallpaper.DEFAULT), "secondary"))
        self.content.append(bar)
        self.grid = flow()
        self.content.append(self.grid)
        for path in wallpaper.gallery():
            self.add_image(path)
        self.refresh_selection()

    def add_image(self, path):
        try:
            with Image.open(path) as source:
                thumbnail = ImageOps.fit(
                    ImageOps.exif_transpose(source).convert("RGB"),
                    (220, 124),
                    method=Image.Resampling.LANCZOS,
                )
                pixbuf = GdkPixbuf.Pixbuf.new_from_bytes(
                    GLib.Bytes.new(thumbnail.tobytes()), GdkPixbuf.Colorspace.RGB,
                    False, 8, 220, 124, 220 * 3,
                )
        except (OSError, ValueError, GLib.Error):
            return
        tile = Gtk.Button()
        tile.add_css_class("wall-card")
        body = box(6)
        picture = Gtk.Picture.new_for_paintable(Gdk.Texture.new_for_pixbuf(pixbuf))
        picture.set_size_request(220, 124)
        picture.set_can_shrink(True)
        picture.set_halign(Gtk.Align.CENTER)
        picture.set_content_fit(Gtk.ContentFit.CONTAIN)
        picture.add_css_class("wall-preview")
        body.append(picture)
        title = label(wallpaper.display_name(path), "tile-title")
        title.set_ellipsize(Pango.EllipsizeMode.END)
        body.append(title)
        tile.set_child(body)
        tile.connect("clicked", lambda _tile: self.apply(path))
        self.grid.append(tile)
        self.tiles.append((path, tile))

    def refresh_selection(self):
        self.footer.set_text(f"Текущие обои · {self.selected['name']}")
        for path, tile in self.tiles:
            tile.remove_css_class("selected")
            if path.name == Path(self.selected.get("source") or "").name:
                tile.add_css_class("selected")

    def apply(self, path):
        try:
            self.selected = wallpaper.apply_wallpaper(path)
            self.refresh_selection()
        except (OSError, ValueError, subprocess.SubprocessError) as error:
            self.footer.set_text(f"Не удалось применить обои: {error}")

    def choose_file(self):
        dialog = Gtk.FileDialog(title="Выбрать изображение")
        image_filter = Gtk.FileFilter()
        image_filter.set_name("Изображения")
        for extension in wallpaper.EXTENSIONS:
            image_filter.add_pattern(f"*{extension}")
            image_filter.add_pattern(f"*{extension.upper()}")
        filters = Gio.ListStore.new(Gtk.FileFilter)
        filters.append(image_filter)
        dialog.set_filters(filters)

        def chosen(_dialog, result):
            try:
                file = dialog.open_finish(result)
                if file.get_path():
                    imported = wallpaper.import_image(Path(file.get_path()))
                    if not any(path == imported for path, _tile in self.tiles):
                        self.add_image(imported)
                    self.apply(imported)
            except GLib.Error:
                pass
            except (OSError, ValueError) as error:
                self.footer.set_text(f"Не удалось добавить изображение: {error}")

        dialog.open(self, None, chosen)


def run(mode):
    app = Gtk.Application(application_id=f"org.goyda.Orbit.{mode.capitalize()}")

    def activate(application):
        existing = application.get_active_window()
        if existing:
            existing.present()
            return
        provider = Gtk.CssProvider()
        provider.load_from_path(str(Path(__file__).with_name("orbit.css")))
        Gtk.StyleContext.add_provider_for_display(
            Gdk.Display.get_default(), provider, Gtk.STYLE_PROVIDER_PRIORITY_APPLICATION
        )
        panel = {"controls": Controls, "telemetry": Telemetry, "wallpapers": Wallpapers}[mode](application)
        panel.present()

    app.connect("activate", activate)
    return app.run([])
