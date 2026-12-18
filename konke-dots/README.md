# Konke Dots

A complete Wayland desktop setup: Hyprland and Niri configs, a custom Quickshell
bar/notification daemon/panels, the Tokyo Night → monochrome theme, Kitty,
Wofi, Starship, Fastfetch, GTK styling, SDDM login theme and a Plymouth boot
splash.

## What's inside

| Area | Files | Notes |
| --- | --- | --- |
| Hyprland | `~/.config/hypr/hyprland.lua`, `hypridle.conf`, `hyprlock.conf` | Requires Hyprland 0.55+ (Lua config) |
| Niri | `~/.config/niri/config.kdl` | Niri 25.x+ |
| Quickshell | `~/.config/quickshell/shell.qml` + `icons/` | Custom bar, panels, notifications, OSD, desktop HUD |
| Desktop scripts | `~/.config/hypr/scripts/` | Screenshots, OSD, wallpaper, settings app, launcher |
| Terminal | `~/.config/kitty/`, `~/.bashrc`, `~/.config/starship.toml` | Kitty + Bash + Starship |
| Launcher | `~/.config/wofi/` | Wofi apps / run / windows / clipboard hub |
| System info | `~/.config/fastfetch/config.jsonc` | |
| GTK | `~/.config/gtk-3.0/gtk.css`, `gtk-4.0/gtk.css` | Monochrome overrides |
| Login | `~/.config/sddm/themes/monochrome/` | Installed with `--system` |
| Boot | `~/.config/plymouth/themes/monochrome/` | Installed with `--system` |

## Quick start

```bash
tar -xzf konke-dots.tar.gz
cd konke-dots
./install.sh --dry-run     # see what will happen
./install.sh               # install user configs (backs up existing files)
./install.sh --deps        # optional: install packages for your distro
./install.sh --system      # optional: SDDM + Plymouth themes (sudo)
```

Existing files are backed up to `~/.konke-dots-backup-<timestamp>`.

## Requirements

- Hyprland **or** Niri (or both)
- Quickshell 0.3+
- Kitty, Wofi, Starship, Fastfetch
- PipeWire + WirePlumber, NetworkManager
- JetBrainsMono Nerd Font
- Plymouth/SDDM only if you want the boot/login themes

See [docs/INSTALL.md](docs/INSTALL.md) for per-distro instructions,
Quickshell build steps and troubleshooting.
