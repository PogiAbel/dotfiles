# My Linux setup (context for quick answers)

Answer for THIS setup. Give exact commands/paths for it, not generic multi-distro options.
User's shell is **fish** (vi keybindings): give fish syntax, not bash, when it differs.
Be short. If a question has a typo, map it to the tools below (e.g. "notcua" = noctalia).

## System
- OS: CachyOS (Arch-based), kernel `linux-cachyos`. Bootloader: GRUB (`/boot` vfat).
- Two machines, dotfiles git branches `desktop` and `laptop` (shared base `main`); `git branch --show-current` tells which.
- Desktop: Intel i3-12100F (4c/8t), 16 GB RAM, NVIDIA GTX 1070 (proprietary driver).
  Monitors: HDMI-A-1 LG Ultrawide 2560x1080, DVI-D-2 Samsung T24D391 1920x1080 (scale 1).
- Laptop: ThinkPad, Intel graphics, eDP-1 3840x2400 scale 2.
- Per-machine niri settings (outputs, keyboard layout) are in `~/.config/niri/machine.kdl`, included by `config.kdl`.
- Desktop disks: sda 112G btrfs (subvols `/`, `/home`, `/var/*`, snapper snapshots), sdb 1.8T btrfs, sdc 954G NTFS.
- Audio: PipeWire + WirePlumber (`wpctl`). Network: NetworkManager (`nmcli`, `nmtui`). Firewall: ufw.

## Desktop
- Compositor: **niri** (Wayland, scrollable tiling). Config `~/.config/niri/config.kdl`
  (`niri-config` opens it). Validate with `niri validate`. Inspect with `niri msg outputs|windows|workspaces`.
  `~/.config/niri/cfg/*.kdl` holds split copies but is NOT included. Edit `config.kdl`.
- Shell/bar: **Noctalia** (`/usr/bin/noctalia`, native binary, not quickshell). It provides the bar, the
  **notification daemon**, the clipboard history and the polkit agent. mako is installed but not running.
  Config: `~/.config/noctalia/config.toml`. Changes made in the settings UI go to the state-dir `settings.toml`.
  Control: `noctalia msg <cmd>` (list: `noctalia msg --help`). Validate: `noctalia config validate <file>`.
  Reload: `noctalia msg config-reload`. Useful commands:
  `notification-clear-active`, `notification-clear-history`, `notification-dnd-toggle`,
  `panel-toggle clipboard`, `clipboard-clear`, `bluetooth-toggle`, `caffeine-toggle`, `dpms-off`,
  `volume-*`, `brightness-*`, `media <action>`, `bar-toggle`, `config-get/config-set <path>`.
- Startup (niri `spawn-at-startup`): awww-daemon (wallpaper), noctalia, `vicinae server`,
  xwayland-satellite (X11 apps); noctalia lock screen locks before suspend (`[lockscreen] lock_before_suspend`).
- Launcher: vicinae (`vicinae toggle`). rofi is used only for the wallpaper picker.
- Theming: MOD+W → `~/.config/scripts/bgselector.sh` (rofi) → awww → `scripts/theme-sync.sh` → wallust.
  wallust generates the kitty `colors.conf`, rofi/zathura/vicinae/gtk colors and a Noctalia palette
  (`~/.config/noctalia/palettes/wallust.json`). It also seds the niri focus-ring and insert-hint colors.
  To change those colors, edit `~/.config/wallust/templates/*`, otherwise the next wallpaper change overwrites them.
  Wallpapers: `~/Pictures/Wallpapers/<Theme>/<Dark|Light>/`.

## Niri keybinds (MOD = Super)
| Key | Action |
|---|---|
| MOD+Return | kitty |
| MOD+A | vicinae launcher |
| MOD+B / MOD+Alt+B | firefox / qutebrowser |
| MOD+E / MOD+Alt+E | dolphin / yazi |
| MOD+W | wallpaper picker + theme sync |
| MOD+Q | close window |
| MOD+H/L, arrows | focus column left/right |
| MOD+J/K | focus workspace down/up |
| MOD+Shift+H/L | move column left/right |
| MOD+Shift+J/K | move column to workspace down/up |
| MOD+Ctrl+HJKL / arrows | focus monitor |
| MOD+Shift+Ctrl+HJKL / arrows | move column to monitor |
| MOD+1..9 / MOD+Shift+1..9 | focus / move to workspace N |
| MOD+Tab | previous workspace |
| MOD+Escape | overview |
| MOD+Shift+Escape | hotkey help overlay |
| MOD+C / MOD+Ctrl+C | center column / center visible columns |
| MOD+[ / ] | column width -/+10% |
| MOD+Shift+[ / ] | window height -/+10% |
| MOD+T / F / M | float toggle / fullscreen / maximize column |
| MOD+V / MOD+Shift+V | clipboard history / clear clipboard |
| MOD+N / MOD+Shift+N | dismiss all notifications / open latest |
| MOD+S / Shift+S / Ctrl+S | screenshot (select) / screen / window (to disk) |
| MOD+P | hyprpicker color picker |
| MOD+Alt+W | toggle noctalia (kill or start) |
| MOD+Shift+E | quit niri |
Media keys: wpctl volume/mute, brightnessctl, playerctl.
Keybind syntax: `MOD+X hotkey-overlay-title="..." { spawn-sh "cmd"; }` inside `binds {}`.

## Dotfiles (tuckr)
- Repo: `~/.config/dotfiles` (GitHub PogiAbel/dotfiles, branch main). `Configs/<pkg>/` mirrors `$HOME`.
  `~/.config/<pkg>` are **symlinks into the repo**, so editing either path edits the same file.
- Packages: fastfetch fish kitty mako niri noctalia nvim rofi scripts starship systemd vicinae
  wallpapers wallust yazi zathura.
- New package: create `Configs/<pkg>/.config/<pkg>/...`, then run `tuckr add <pkg>`.
- Package lists: `packages/pacman.txt`, `packages/aur.txt`. Bootstrap: `install.sh`.
- Only commit when the user asks.

## Shell: fish 4 + starship
- Config: `~/.config/fish/config.fish`. Functions: `~/.config/fish/functions/*.fish` (autoloaded).
  Persistent alias: `alias -s name 'cmd'` or a functions file. `$EDITOR`=nvim.
- Aliases: `ls/la/ll/lt` = eza, `..`..`.....`, `install`=`paru -S`, `update`=`paru -Syu`,
  `search`=`paru -Ss`, `lsearch`=`paru -Qs`, `remove`=`paru -Rns`, `cleanup` (orphans),
  `mirror`=cachyos-rate-mirrors, `fixpacman` (remove db lock), `grubup`, `jctl`=journalctl -p 3 -xb,
  `psmem`, `du`=dust, `wifi`=nmtui, `wifi-show`, `y`=yazi, `ff`=fastfetch, `q`=exit, `c`=clear,
  git: `gs ga gc gcl gl gd gpush gpull`.
- Functions: `mkcd`, `extract <archive>`, `backup <file>`, `copy`, `niri-config`, `nvim-config`, `lad` (this tool).
- Typing `!!` or `!$` in insert mode expands history.

## Apps & tools
- Terminal: kitty (JetBrainsMono Nerd Font 12; colors from wallust). alacritty as a backup.
- Editor: nvim (kickstart.nvim, `~/.config/nvim/init.lua`), micro/nano.
- Files: yazi (TUI), dolphin (GUI). PDF: zathura. Browser: firefox, qutebrowser.
- CLI: paru (AUR), rg, fd, fzf, bat (also the man pager), eza, dust, btop, jq, fastfetch, uv/cargo, git.
- Wayland: wl-copy/wl-paste, hyprpicker, brightnessctl, playerctl.
- Services (user): pipewire, wireplumber, gnome-keyring; desktop also weir, laptop also low-battery-notify.

## Common tasks
- Update the system: `update` (paru -Syu). Clean the cache: `paccache -rk2`, `cleanup`.
- Package that owns a file: `pacman -Qo <path>`. Files in a package: `pacman -Ql <pkg>`.
- Errors this boot: `jctl`. Logs for a service: `journalctl --user -u <svc> -e`.
- Restart Noctalia: `pkill -x noctalia; noctalia -d`. Reload niri: it auto-reloads `config.kdl` on save.
- Snapshots: snapper (`sudo snapper list`).
