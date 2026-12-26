# GoydaOS — NixOS configuration

## Goyda Orbit

The Hyprland desktop uses a compact Catppuccin-inspired orbital panel, a
wallpaper gallery (initially `space-mocha.png`), a matching lock screen, and a single Macchiato
cursor theme for Wayland, XWayland, GTK, Qt and Flatpak. Waybar selects its
compact or wide layout per output, shows that output's workspaces, and hides
unavailable battery / Bluetooth modules on desktops. The custom Python
telemetry module shows CPU and memory use. Click it for live graphs, disk,
temperature, network and process details. Right-click opens btop and
middle-click opens bottom. The settings button opens a GTK quick-settings
panel, right-click opens the wallpaper gallery. The bell opens the
notification center, right-click toggles Do Not Disturb.

| Shortcut | Action |
| --- | --- |
| Super+Space | Fuzzel application launcher |
| Super+R | Wofi backup launcher |
| Super+Tab | Cycle windows |
| Super+D | Quick settings, including screen information |
| Super+W | Wallpaper gallery |
| Super+G | Live system monitor |
| Super+H | Keybind reference |
| Super+N | Notifications |
| Super+Shift+V | Clipboard history (last 80 entries) |
| Super+Shift+P | Color picker, copies the color |
| Super+S / Print | Complete / selected-region screenshot, saved and copied |
| Super+Alt+arrows | Focus a monitor |
| Super+Alt+Shift+arrows | Move a window to a monitor |
| Three-finger horizontal swipe | Switch workspaces |
| Super+M | Power menu with confirmation |

Idle lock is enabled after 10 minutes and displays turn off after 15 minutes.
The idle-inhibitor button in the panel is available when a display must stay
awake. Clipboard history can be cleared from the quick settings menu.

### Wallpaper selection

Open the gallery with Super+W, click a preview, or import an image file.
Imported files are copied to `~/Pictures/Wallpapers`, with their original
contents preserved.
Images from `assets/wallpapers` and `~/Pictures/Wallpapers` appear in the
gallery. The selected image is stored in
`$XDG_STATE_HOME/goyda-orbit/wallpaper.png` (normally
`~/.local/state/goyda-orbit/wallpaper.png`) and applied to all outputs and
Hyprlock. It survives login and NixOS rebuilds. The selector also has a CLI:

```bash
goyda-orbit wallpaper-set ~/Pictures/Wallpapers/image.jpg
```

### Terminal tools

CPU and process monitors: `btop`, `btm`, `procs`. Storage: `duf`,
`dust`, `yazi`. Everyday commands: `eza`, `bat`, `fd`, `jq`,
`zoxide` (use `z` in Fish), `fastfetch`, `lazygit`, `tldr`,
`hyperfine` and `tty-clock`.

The currently locked Anki 26.11 recipe fails its offline dependency
resolution. Until that recipe is fixed, the Anki application uses the
previously verified nixpkgs revision (26.09.4) via the `nixpkgs-anki` input.
All other applications continue to use the main package set.

### Reuse on another PC or laptop

The shared configuration is independent of display connector names. The
desktop's two Dell displays have EDID-based positioning in
`hosts/goyda-os/monitors.lua`. Other displays use their preferred modes and
automatic scaling, and a new host does not need a monitor profile.

On another installed x86_64 UEFI NixOS device, copy this repository and
generate that device's own hardware configuration. For example:

```bash
mkdir -p hosts/goyda-laptop
sudo nixos-generate-config --show-hardware-config > hosts/goyda-laptop/hardware-configuration.nix
```

Add this entry inside `nixosConfigurations` in `flake.nix`:

```nix
goyda-laptop = makeSystem {
  hostname = "goyda-laptop";
  hardwareConfig = ./hosts/goyda-laptop/hardware-configuration.nix;
};
```

For a custom display layout, optionally set `monitorConfig` to a Lua file in
that host's directory after inspecting `hyprctl monitors`. The common account
name is set by `user` in the flake. New machines need their own disk UUIDs,
boot setup, and password for the account. Build and test the new output using
the safe-install steps below, substituting `goyda-laptop` for `goyda-os`.

## Recovery after the Hyprland update (December 2026)

The `nixos-unstable` revision in `flake.lock` already contains Hyprland 0.57.2.
Since 0.57, Hyprland only reads Lua configuration. Home Manager now generates
`~/.config/hypr/hyprland.lua` from `home-manager/hyprland/hyprland.lua` and is
activated by `nixos-rebuild` itself. The existing NixOS and Home Manager
`stateVersion = "25.05"` values are retained.

### Outputs

| Output | Purpose |
| --- | --- |
| `goyda-os` | Normal system: Hyprland, Home Manager, Rider, official AmneziaVPN 5.1.1.10 |
| `goyda-os-vpn-fallback` | Same desktop with nixpkgs AmneziaVPN and the 1100/1103 key-format workaround |
| `goyda-os-recovery` | Same disks and user, rescue system with Xfce by default, without Home Manager activation, Steam, Transmission service or AmneziaVPN |

All three outputs use the same physical host, `goyda-os`; hardware and
partition configuration is unchanged. Xfce is also available in the normal
configuration. SDDM uses its default theme and X11 greeter; Hyprland itself
still runs on Wayland. Automatic cleanup of old generations is disabled.
Firefox and Telegram are opened manually instead of immediately at login.

## Safe installation on NixOS

These commands run on NixOS, **not Windows**. Start with a TTY
(`Ctrl+Alt+F3`) or choose an older working NixOS generation at boot. Copy or
check out the updated configuration in your flake directory and use Bash for
the examples. `path:` includes new files even if they are not tracked by Git.

```bash
cd ~/flake
nix flake check "path:$(pwd)" --no-build --show-trace
nixos-rebuild build --flake "path:$(pwd)#goyda-os" --show-trace
```

Only if the build succeeds, try the new configuration temporarily from a TTY:

```bash
sudo nixos-rebuild test --flake "path:$(pwd)#goyda-os"
```

Select the regular **Hyprland** session in SDDM. `Super+Q` opens Kitty,
`Super+Space` opens Fuzzel, `Super+R` opens Wofi. If Hyprland fails, choose
**Xfce** in SDDM instead. Once validated, persist the generation:

```bash
sudo nixos-rebuild switch --flake "path:$(pwd)#goyda-os"
```

If the official VPN package or another Home Manager package fails to build,
recover the desktop without it:

```bash
nixos-rebuild build --flake "path:$(pwd)#goyda-os-recovery" --show-trace
sudo nixos-rebuild boot --flake "path:$(pwd)#goyda-os-recovery"
sudo reboot
```

To try the patched nixpkgs VPN instead, replace `goyda-os` with
`goyda-os-vpn-fallback` in the build/test commands. Do not run `nix flake update`
until a working system has been verified. If necessary, select an older
generation in the systemd-boot menu or run `sudo nixos-rebuild switch --rollback`
from a TTY.

### Login diagnostics

```bash
systemctl status display-manager.service
journalctl -b -u display-manager.service --no-pager -n 150
journalctl -b -u home-manager-stalcker.service --no-pager -n 150
journalctl --user -b --no-pager -n 150
ls -l ~/.config/hypr/hyprland.lua
Hyprland --verify-config --config ~/.config/hypr/hyprland.lua
```

If Home Manager reports a collision with an unmanaged generated file, back
up **only that file** (and any existing `.hm-backup` with a distinct name) and
retry. Do not delete the configuration directory or all user data. Do not run
standalone `home-manager switch` in parallel with integrated Home Manager.

## AmneziaVPN

The official release 5.1.1.10 is downloaded by Nix using the published SHA-256;
the installer is not executed. The derivation unpacks the vendor's Qt runtime
without mixing it with Nixpkgs Qt plugins. The interface uses XWayland/XCB and
must be launched as the normal user. The standard NixOS program module
registers the root daemon, DNS service and systemd boot target, so manual
`sudo AmneziaVPN-service` is unnecessary. Two wg-quick symlinks accommodate
the official binary's hard-coded helper lookup.

```bash
systemctl is-enabled AmneziaVPN.service
systemctl is-active AmneziaVPN.service
systemctl status AmneziaVPN.service
journalctl -b -u AmneziaVPN.service --no-pager -n 150
AmneziaVPN
```

1103 means that an API configuration request timed out. The official binary
uses the vendor's API configuration rather than nixpkgs' reconstructed keys;
the source fallback also removes a stray escaped newline from the AGW PEM
keys. This targets the reported NixOS issue, but an ISP, expired subscription,
API outage or connection limit can also cause 1103. Do not paste your VPN key
or account details into public logs or erase all application data as a first
troubleshooting step. Export a backup before re-importing a connection.

References:
- [Hyprland 0.57 release](https://hypr.land/news/update57/)
- [Hyprland Lua configuration](https://wiki.hypr.land/0.57.0/configuring/start/)
- [AmneziaVPN 5.1.1.10 official release](https://github.com/amnezia-vpn/amnezia-client/releases/tag/5.1.1.10)
- [Nixpkgs issue #474746 (1103 workaround)](https://github.com/NixOS/nixpkgs/issues/474746)
- [Amnezia error codes](https://docs.amnezia.org/troubleshooting/error-codes/)
- [MIT packaging reference](https://github.com/terrentii/amnezia_vpn_nix)

## Development packages

The locked unstable Rider 2026.2.4 is marked insecure (Nixpkgs issue #590447).
The recipe for Rider 2026.3.2 is taken from the already locked nixpkgs master
revision and uses dependencies from the main package set. No insecure-package
whitelist is enabled. The combined SDK environment now uses .NET 10 LTS and
.NET 11. Older target frameworks may need a per-project development environment.

## Linux CI

GitHub Actions evaluates the normal, fallback and recovery configurations,
validates the generated Lua using the actual Hyprland binary, and builds the
official Amnezia package and the complete recovery system. After evaluation
and Amnezia succeed, pushes and pull requests also build the normal system
closure. CI cannot test a real login, GPU, network, or VPN account.

