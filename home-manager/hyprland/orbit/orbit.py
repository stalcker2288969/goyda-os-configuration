#!/usr/bin/env python3
"""Goyda Orbit shell utilities and GTK panels."""

import argparse
import sys

import telemetry
import wallpaper


def main():
    parser = argparse.ArgumentParser(description="Goyda Orbit")
    parser.add_argument("mode", choices=(
        "controls", "telemetry", "wallpapers", "status",
        "wallpaper-init", "wallpaper-set",
    ))
    parser.add_argument("file", nargs="?")
    parser.add_argument("--compact", action="store_true")
    parser.add_argument("--once", action="store_true")
    args = parser.parse_args()

    if args.mode == "status":
        try:
            telemetry.waybar_status(args.compact, args.once)
        except BrokenPipeError:
            return 0
    elif args.mode == "wallpaper-init":
        wallpaper.ensure_wallpaper()
    elif args.mode == "wallpaper-set":
        if not args.file:
            parser.error("wallpaper-set requires an image path")
        print(wallpaper.apply_wallpaper(args.file)["name"])
    else:
        # Keep the streaming Waybar process independent of GTK.
        from ui import run
        return run(args.mode)
    return 0


if __name__ == "__main__":
    sys.exit(main())
