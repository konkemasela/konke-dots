# Installation Guide

Tested on Arch Linux. Package names on other distributions change between
releases, so treat the lists below as a starting point and search your
distro's repositories if something is missing.

## 0. Supported systems

| Distro | Config install | Hyprland | Niri | Quickshell |
| --- | --- | --- | --- | --- |
| Arch / EndeavourOS / Artix | ✅ | package | package | package |
| Debian / Ubuntu / Mint | ✅ | release dependent | build / repo | build from source |
| Fedora | ✅ | package (recent) | package / COPR | build from source |
| openSUSE Tumbleweed | ✅ | OSS repo | OSS / OBS | build from source |

The dotfiles themselves are distro-independent; only the packages differ.

## 1. Packages

### Arch Linux

```bash
sudo pacman -S --needed hyprland niri quickshell kitty wofi starship fastfetch \
  cliphist wl-clipboard grim slurp swaybg brightnessctl pipewire wireplumber \
  pipewire-pulse networkmanager polkit-kde-agent hypridle hyprlock sddm plymouth \
  ttf-jetbrains-mono-nerd python-gobject gtk3 gtk4 qt6-wayland curl
# optional
sudo pacman -S --needed pavucontrol blueman nm-connection-editor hyprsunset \
  power-profiles-daemon playerctl cava
```

### Debian / Ubuntu / Mint

```bash
sudo apt update
sudo apt install kitty wofi fastfetch cliphist wl-clipboard grim slurp swaybg \
  brightnessctl pipewire wireplumber pipewire-pulse network-manager \
  polkit-kde-agent-1 sddm plymouth fonts-jetbrains-mono python3-gi \
  gir1.2-gtk-3.0 libgtk-4-1 curl
```

Hyprland, Niri, Quickshell and Starship may not be in stable repos. Use
backports/testing/sid, a vendor repo, or build from source. Starship also has a
standalone installer: `curl -sS https://starship.rs/install.sh | sh`.

### Fedora

```bash
sudo dnf install kitty wofi starship fastfetch cliphist wl-clipboard grim slurp \
  swaybg brightnessctl pipewire wireplumber NetworkManager polkit-kde \
  sddm plymouth jetbrains-mono-fonts-all python3-gobject gtk3 gtk4 curl
```

Hyprland is packaged in recent Fedora releases (`sudo dnf install hyprland`,
plus `hypridle hyprlock` if available). Niri may be in the repos or a COPR.
Quickshell must be built from source (section 3).

### openSUSE Tumbleweed

```bash
sudo zypper install kitty wofi starship fastfetch cliphist wl-clipboard grim \
  slurp swaybg brightnessctl pipewire wireplumber NetworkManager \
  polkit-kde-agent-6 sddm plymouth jetbrains-mono-fonts python3-gobject \
  gtk3-tools gtk4-tools curl
```

Check `zypper search hyprland niri` for compositor availability. Quickshell
must be built from source.

### Other distributions

Install the equivalents of: kitty, wofi, starship, fastfetch, cliphist,
wl-clipboard, grim, slurp, swaybg, brightnessctl, PipeWire, WirePlumber,
NetworkManager, a polkit agent, python3, Gtk 3/4, curl, and a Nerd Font.

## 2. Nerd Font (required for icons)

The bar, Kitty and Wofi use Nerd Font glyphs.

```bash
mkdir -p ~/.local/share/fonts
cd /tmp
curl -LO https://github.com/ryanoasis/nerd-fonts/releases/latest/download/JetBrainsMono.zip
unzip -o JetBrainsMono.zip -d ~/.local/share/fonts/JetBrainsMono
fc-cache -f
```

If your distro packages `ttf-jetbrains-mono-nerd` (Arch) or similar, that is
enough.

## 3. Quickshell

On Arch: `sudo pacman -S quickshell`.

On other distros, build from source:

```bash
# install build tools + Qt6 dev packages first (names vary by distro)
# e.g. cmake ninja pkgconf qt6-base-devel qt6-declarative-devel qt6-wayland-devel
git clone https://github.com/quickshell-mirror/quickshell.git
cd quickshell
cmake -B build -G Ninja -DCMAKE_BUILD_TYPE=Release
cmake --build build
sudo cmake --install build
```

Optional service modules (PipeWire, UPower, Bluetooth, MPRIS, SystemTray) need
their development libraries installed at build time. Documentation:
<https://quickshell.org/docs/>.

## 4. Hyprland and Niri

- **Hyprland 0.55+** is required for the Lua configuration
  (`hyprland.lua`). Older versions cannot read this config.
- **Niri 25.x+** is recommended for the KDL configuration.

Install at least one compositor, then choose it in the SDDM session menu (or
start it from a TTY with `Hyprland` / `niri-session`).

## 5. Install the dotfiles

```bash
cd konke-dots
./install.sh --dry-run
./install.sh
```

This copies everything under `home/` into your `$HOME`, backing up any file it
overwrites to `~/.konke-dots-backup-<timestamp>`.

Then:

```bash
# restart the bar in a running session
pkill -x quickshell; quickshell -c ~/.config/quickshell &

# Hyprland
hyprctl reload

# Niri reloads its config automatically
```

## 6. SDDM login theme (optional)

```bash
./install.sh --system
# or manually:
sudo cp -r ~/.config/sddm/themes/monochrome /usr/share/sddm/themes/
echo -e '[Theme]\nCurrent=monochrome' | sudo tee /etc/sddm.conf.d/10-theme.conf
```

The theme is written for SDDM's Qt5 greeter (versioned QML imports), so it also
works with the Qt6 greeter.

Do not restart SDDM from inside your desktop session - it will end the session.
The theme appears on the next login screen.

## 7. Plymouth boot splash (optional)

```bash
./install.sh --system
# or manually:
sudo cp -r ~/.config/plymouth/themes/monochrome /usr/share/plymouth/themes/
sudo plymouth-set-default-theme -R monochrome
```

Make sure `splash` is in your kernel command line (this system already uses
`quiet splash`). Rebuilding the initramfs is done by `-R`; on Debian use
`sudo update-initramfs -u`, on Fedora/dracut `sudo dracut -f`.

## 8. Session services

For notifications, audio, networking and the bar to work, your session needs:

- PipeWire + WirePlumber (audio)
- NetworkManager (Wi-Fi)
- A polkit agent (`polkit-kde-agent` / `polkit-kde-agent-1`)
- Quickshell (bar + notification daemon)
- `hypridle` for idle/lock (Hyprland/Niri autostart config handles this)

Only one notification daemon can run: stop `dunst`, `mako` or `swaync` if they
are enabled.

## 9. Troubleshooting

**Bar doesn't start**  
Run `quickshell -c ~/.config/quickshell` in a terminal and read the errors.
Most common cause: Quickshell built against a different Qt version than the
system has - rebuild Quickshell.

**SDDM falls back to its default theme**  
Check `journalctl -u sddm -b | tail -50`. The usual cause is Qt5 vs Qt6 QML
import differences or a theme readable only by root. Verify permissions:
`sudo chmod -R a+rX /usr/share/sddm/themes/monochrome`.

**No blur**  
Blur needs `decoration:blur:enabled = true` and a compositor that supports it
(Hyprland). Niri has no blur. Check `hyprctl getoption decoration:blur:enabled`.

**Icons show as boxes**  
The Nerd Font is missing: reinstall it and run `fc-cache -f`.

**Notifications don't appear**  
Another daemon owns `org.freedesktop.Notifications`. Run
`busctl --user status org.freedesktop.Notifications` and stop dunst/mako/swaync.

**Wrong monitor layout**  
Edit `~/.config/hypr/monitors.json` (Hyprland) or the `output` blocks in
`~/.config/niri/config.kdl` (Niri), or use the Monitors page in the settings app.

**Volume/brightness keys do nothing**  
The keybinds call `~/.config/hypr/scripts/volume_osd.sh` and
`brightness_osd.sh`; make sure `wpctl` and `brightnessctl` work, and that the
script files are executable (`chmod +x ~/.config/hypr/scripts/*.sh`).

## 10. Uninstall

```bash
rm -rf ~/.config/hypr ~/.config/quickshell   # or restore selectively
cp -a ~/.konke-dots-backup-<timestamp>/. ~/
```

System themes can be removed with:

```bash
sudo rm -rf /usr/share/sddm/themes/monochrome /usr/share/plymouth/themes/monochrome
sudo plymouth-set-default-theme -R spinner
```
