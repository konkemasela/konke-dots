#!/usr/bin/env bash
# Konke Dots - Konke Dots installer
#
# Usage:
#   ./install.sh                 install user configs (backup first)
#   ./install.sh --dry-run       show what would happen
#   ./install.sh --deps          install packages for this distro first
#   ./install.sh --system        also install SDDM + Plymouth themes (needs sudo)
#   ./install.sh --deps --system full install
set -euo pipefail

SRC="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
HOME_SRC="$SRC/home"
STAMP="$(date +%Y%m%d-%H%M%S)"
BACKUP="$HOME/.konke-dots-backup-$STAMP"
DRY=0
DEPS=0
SYSTEM=0

for arg in "$@"; do
  case "$arg" in
    --dry-run) DRY=1 ;;
    --deps)    DEPS=1 ;;
    --system)  SYSTEM=1 ;;
    -h|--help)
      cat <<'USAGE'
Konke Dots installer

Usage:
  ./install.sh                 install user configs (backup first)
  ./install.sh --dry-run       show what would happen
  ./install.sh --deps          install packages for this distro first
  ./install.sh --system        also install SDDM + Plymouth themes (needs sudo)
  ./install.sh --deps --system full install
USAGE
      exit 0 ;;
    *) echo "Unknown option: $arg (try --help)" >&2; exit 1 ;;
  esac
done

# ---------------------------------------------------------------- distro
family="unknown"
distro="unknown"
if [ -r /etc/os-release ]; then
  # shellcheck disable=SC1091
  . /etc/os-release
  distro="${ID:-unknown}"
  case "${ID:-} ${ID_LIKE:-}" in
    *arch*|*artix*|*endeavouros*|*garuda*) family="arch" ;;
    *debian*|*ubuntu*|*mint*|*pop*|*elementary*|*zorin*) family="debian" ;;
    *fedora*|*rhel*|*centos*|*nobara*) family="fedora" ;;
    *suse*|*opensuse*) family="suse" ;;
    *) family="unknown" ;;
  esac
fi
echo "Detected: ${distro} (${family} family)"

# ---------------------------------------------------------------- deps
install_deps() {
  local -a pkgs
  case "$family" in
    arch)
      pkgs=(hyprland niri quickshell kitty wofi starship fastfetch cliphist wl-clipboard
            grim slurp swaybg brightnessctl pipewire wireplumber pipewire-pulse
            networkmanager polkit-kde-agent hypridle hyprlock sddm plymouth
            ttf-jetbrains-mono-nerd python-gobject gtk3 gtk4 qt6-wayland curl)
      sudo pacman -S --needed --noconfirm "${pkgs[@]}" || echo "Some packages failed to install - continuing."
      ;;
    debian)
      pkgs=(kitty wofi fastfetch cliphist wl-clipboard grim slurp swaybg brightnessctl
            pipewire wireplumber pipewire-pulse network-manager polkit-kde-agent-1
            sddm plymouth fonts-jetbrains-mono python3-gi gir1.2-gtk-3.0 libgtk-4-1 curl)
      sudo apt update
      sudo apt install -y "${pkgs[@]}" || echo "Some packages failed to install - continuing."
      echo "NOTE: Hyprland, Niri, Quickshell and Starship may need upstream repos or source builds on Debian/Ubuntu."
      ;;
    fedora)
      pkgs=(kitty wofi starship fastfetch cliphist wl-clipboard grim slurp swaybg
            brightnessctl pipewire wireplumber NetworkManager polkit-kde
            sddm plymouth jetbrains-mono-fonts-all python3-gobject gtk3 gtk4 curl)
      sudo dnf install -y "${pkgs[@]}" || echo "Some packages failed to install - continuing."
      echo "NOTE: Hyprland/Niri availability varies by Fedora release; Quickshell is built from source."
      ;;
    suse)
      pkgs=(kitty wofi starship fastfetch cliphist wl-clipboard grim slurp swaybg
            brightnessctl pipewire wireplumber NetworkManager polkit-kde-agent-6
            sddm plymouth jetbrains-mono-fonts python3-gobject gtk3-tools gtk4-tools curl)
      sudo zypper install -y "${pkgs[@]}" || echo "Some packages failed to install - continuing."
      echo "NOTE: Hyprland/Niri/Quickshell availability varies; check OSS or build from source."
      ;;
    *)
      echo "Unknown distro - install these manually:"
      echo "  kitty wofi starship fastfetch cliphist wl-clipboard grim slurp swaybg"
      echo "  brightnessctl pipewire wireplumber NetworkManager polkit agent sddm"
      echo "  plymouth JetBrainsMono Nerd Font python3 gtk3 gtk4 curl"
      echo "  plus Hyprland or Niri and Quickshell (see docs/INSTALL.md)"
      ;;
  esac
}

if [ "$DEPS" = 1 ]; then
  install_deps
fi

# ---------------------------------------------------------------- user configs
install_path() {
  local rel="$1"
  local src="$HOME_SRC/$rel"
  local dst="$HOME/$rel"
  [ -e "$src" ] || return 0
  if [ "$DRY" = 1 ]; then
    echo "would install $rel"
    return 0
  fi
  if [ -e "$dst" ]; then
    mkdir -p "$BACKUP/$(dirname "$rel")"
    cp -a "$dst" "$BACKUP/$rel"
    echo "backed up  $rel"
  fi
  mkdir -p "$(dirname "$dst")"
  if [ -d "$src" ]; then
    mkdir -p "$dst"
    cp -a "$src/." "$dst/"
  else
    cp -a "$src" "$dst"
  fi
  echo "installed  $rel"
}

echo
echo "Installing user configuration..."
for rel in \
  .config/hypr \
  .config/quickshell \
  .config/niri \
  .config/kitty \
  .config/wofi \
  .config/fastfetch \
  .config/gtk-3.0 \
  .config/gtk-4.0 \
  .config/starship.toml \
  .bashrc
do
  install_path "$rel"
done

# themes are user-owned copies; system install is optional
install_path .config/sddm
install_path .config/plymouth

if [ -e "$BACKUP" ]; then
  echo
  echo "Previous files backed up to: $BACKUP"
fi

# ---------------------------------------------------------------- system bits
if [ "$SYSTEM" = 1 ]; then
  echo
  echo "Installing SDDM + Plymouth themes (sudo)..."
  sudo -v

  if [ -d "$HOME/.config/sddm/themes/monochrome" ]; then
    sudo mkdir -p /usr/share/sddm/themes/monochrome
    sudo cp -a "$HOME/.config/sddm/themes/monochrome/." /usr/share/sddm/themes/monochrome/
    sudo chmod -R a+rX /usr/share/sddm/themes/monochrome
    sudo mkdir -p /etc/sddm.conf.d
    printf '[Theme]\nCurrent=monochrome\n' | sudo tee /etc/sddm.conf.d/10-theme.conf >/dev/null
    echo "SDDM theme installed (takes effect on next login screen)."
  fi

  if [ -d "$HOME/.config/plymouth/themes/monochrome" ] && command -v plymouth-set-default-theme >/dev/null; then
    sudo mkdir -p /usr/share/plymouth/themes/monochrome
    sudo cp -a "$HOME/.config/plymouth/themes/monochrome/." /usr/share/plymouth/themes/monochrome/
    sudo chmod -R a+rX /usr/share/plymouth/themes/monochrome
    sudo plymouth-set-default-theme -R monochrome || sudo plymouth-set-default-theme monochrome
    echo "Plymouth theme installed. Make sure 'splash' is in your kernel command line."
  fi
fi

# ---------------------------------------------------------------- finish
cat <<EOF

Done.

Next steps:
  • Log out and back in (or restart Quickshell):
      pkill -x quickshell; quickshell -c ~/.config/quickshell &
  • Hyprland: hyprctl reload       Niri: config reloads automatically
  • Pick your session (Hyprland or Niri) in SDDM.
  • System themes (optional):
      ./install.sh --system
  • Read docs/INSTALL.md for distro-specific notes and troubleshooting.
EOF
