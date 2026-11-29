#!/bin/bash
# Fresh CachyOS setup: packages, GTK/icon themes, dotfiles (tuckr), services, shell.
# Usage: git clone <this repo> ~/.config/dotfiles && ~/.config/dotfiles/install.sh
set -euo pipefail

DOTDIR="$HOME/.config/dotfiles" # tuckr only looks here (or ~/.dotfiles)
[[ "$(cd "$(dirname "$0")" && pwd)" == "$DOTDIR" ]] || { echo "Clone this repo to $DOTDIR first"; exit 1; }
[[ $EUID -ne 0 ]] || { echo "Run as your user, not root"; exit 1; }
command -v pacman > /dev/null || { echo "Not an Arch-based system"; exit 1; }

pkgs() { grep -vE '^\s*(#|$)' "$DOTDIR/packages/$1"; }

echo "==> Installing packages"
sudo pacman -Syu --needed --noconfirm $(pkgs pacman.txt)
command -v paru > /dev/null || sudo pacman -S --needed --noconfirm paru
paru -S --needed --noconfirm $(pkgs aur.txt)

echo "==> Installing GTK/icon themes used by theme-sync.sh"
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
theme() { # <dir-to-check> <repo> <subdir> <install args...>
  local check=$1 repo=$2 sub=$3
  shift 3
  [[ -e "$check" ]] && return
  [[ -d "$tmp/${repo##*/}" ]] || git clone --depth=1 "https://github.com/$repo" "$tmp/${repo##*/}"
  (cd "$tmp/${repo##*/}/$sub" && ./install.sh "$@")
}
theme ~/.themes/Colloid-Dark vinceliuice/Colloid-gtk-theme . --libadwaita --tweaks all rimless
theme ~/.themes/Colloid-Grey-Dark vinceliuice/Colloid-gtk-theme . --libadwaita --theme grey --tweaks black rimless
theme ~/.themes/Rosepine-Dark-Moon Fausto-Korpsvart/Rose-Pine-GTK-Theme themes --libadwaita --tweaks moon macos
theme ~/.themes/Osaka-Dark-Solarized Fausto-Korpsvart/Osaka-GTK-Theme themes --libadwaita --tweaks solarized macos
theme ~/.icons/Colloid vinceliuice/Colloid-icon-theme . -d "$HOME/.icons" --scheme all --bold

echo "==> Installing qml-niri plugin (niri IPC for quickshell)"
qml_dir=/usr/lib/qt6/qml
if [[ ! -e "$qml_dir/Niri/qmldir" ]]; then
  git clone --depth=1 --branch v0.2.0 https://github.com/imiric/qml-niri "$tmp/qml-niri"
  cmake -S "$tmp/qml-niri" -B "$tmp/qml-niri/build" && make -C "$tmp/qml-niri/build" -j"$(nproc)"
  sudo cp -r "$tmp/qml-niri/build/Niri" "$qml_dir/"
fi

echo "==> Linking dotfiles"
backup="$HOME/.config-backup-$(date +%Y%m%d-%H%M%S)"
cp -a "$HOME/.config" "$backup" # tuckr -f overwrites conflicts; keep the originals
echo "    old ~/.config backed up to $backup"
tuckr add -f -y '*'

echo "==> Services and shell"
systemctl --user enable low-battery-notify.service
[[ "$SHELL" == */fish ]] || chsh -s /usr/bin/fish

echo "==> Done. Log out and pick niri at the login screen."
