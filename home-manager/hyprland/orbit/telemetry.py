"""System data for the Waybar indicator and interactive monitor."""

import json
import time

import psutil


GIB = 1024 ** 3


def format_bytes_per_second(value):
    for unit in ("B/s", "KiB/s", "MiB/s", "GiB/s"):
        if value < 1024 or unit == "GiB/s":
            return f"{value:.1f} {unit}"
        value /= 1024


def temperature():
    try:
        sensors = psutil.sensors_temperatures()
        values = [
            entry.current for entries in sensors.values() for entry in entries
            if 0 < entry.current < 125
        ]
        return max(values, default=None)
    except (OSError, AttributeError):
        return None


class Sampler:
    def __init__(self):
        psutil.cpu_percent(interval=None)
        self.last_time = time.monotonic()
        self.last_net = psutil.net_io_counters()

    def snapshot(self):
        now = time.monotonic()
        net = psutil.net_io_counters()
        elapsed = max(now - self.last_time, 0.001)
        download = upload = 0
        if net is not None and self.last_net is not None:
            download = max(0, net.bytes_recv - self.last_net.bytes_recv) / elapsed
            upload = max(0, net.bytes_sent - self.last_net.bytes_sent) / elapsed
        self.last_time, self.last_net = now, net

        memory = psutil.virtual_memory()
        disk = psutil.disk_usage("/")
        return {
            "cpu": psutil.cpu_percent(interval=None),
            "memory": memory.percent,
            "memory_used": (memory.total - memory.available) / GIB,
            "memory_total": memory.total / GIB,
            "disk": disk.percent,
            "disk_free": disk.free / GIB,
            "temperature": temperature(),
            "download": download,
            "upload": upload,
        }


def waybar_status(compact=False, once=False):
    sampler = Sampler()
    time.sleep(0.25)
    while True:
        data = sampler.snapshot()
        cpu, memory, disk = data["cpu"], data["memory"], data["disk"]
        temp = data["temperature"]
        thermal = f"\nМакс. температура {temp:.0f} °C" if temp is not None else ""
        pressure = max(cpu, memory, disk)
        level = "critical" if pressure >= 90 or (temp is not None and temp >= 90) else (
            "warning" if pressure >= 75 or (temp is not None and temp >= 80) else "normal"
        )
        label = f"󰓅 {cpu:.0f}%" if compact else f"󰍛 {cpu:.0f}%  ·  󰘚 {memory:.0f}%"
        tooltip = (
            f"CPU {cpu:.0f}%  ·  RAM {data['memory_used']:.1f}/{data['memory_total']:.1f} GiB"
            f"\nДиск / — свободно {data['disk_free']:.1f} GiB{thermal}"
            f"\n↓ {format_bytes_per_second(data['download'])}  ↑ {format_bytes_per_second(data['upload'])}"
            "\nЛКМ — монитор системы · ПКМ — btop"
        )
        print(json.dumps({"text": label, "tooltip": tooltip, "class": level},
                         ensure_ascii=False), flush=True)
        if once:
            return
        time.sleep(3)


def top_processes():
    processes = []
    for proc in psutil.process_iter(["name", "cpu_percent", "memory_percent"]):
        info = proc.info
        cpu = info.get("cpu_percent") or 0
        memory = info.get("memory_percent") or 0
        if cpu or memory:
            processes.append((info.get("name") or "?", cpu, memory))
    return sorted(processes, key=lambda item: (item[1], item[2]), reverse=True)[:5]
