# Dotfiles context (CachyOS + niri, ThinkPad laptop)

## Layout
- Repo lives at `~/.config/dotfiles` (tuckr requires this path). `Configs/<pkg>/` mirrors `$HOME`;
  `~/.config/<pkg>` are tuckr symlinks into the repo, so editing the repo edits the live config.
- New package: create `Configs/<pkg>/.config/<pkg>/...`, then `tuckr add <pkg>` (it prints harmless
  "No such file" errors; check with `readlink -e`).
- `install.sh`: fresh-install bootstrap (pacman + paru lists in `packages/`, GTK/icon themes,
  qml-niri plugin v0.2.0 → `/usr/lib/qt6/qml/Niri`, backup `~/.config`, `tuckr add -f '*'`, services, fish).
  Keep `packages/pacman.txt` / `aur.txt` in sync when adding dependencies (desktop packages only).
- Originally based on saatvik333/niri-dotfiles (`~/.dotfiles-sevens`, now only a backup).

## Theming pipeline
- MOD+W → `scripts/bgselector.sh` (rofi) → awww → `scripts/theme-sync.sh` → wallust.
- Wallpapers in `Pictures/Wallpapers/<Theme>/<Dark|Light>/`; `custom/` always regenerates colors from the image.
- wallust **generates** kitty `colors.conf`, mako `config`, rofi colors, zathurarc, vicinae, gtk colors:
  edit `Configs/wallust/.config/wallust/templates/*` AND the generated file (or the change is lost on next wallpaper).
- theme-sync seds niri `focus-ring active-color` (foreground) and `insert-hint color` (background).
- Generated color files show up in `git status` after every wallpaper change; that is expected.

## Quickshell bar (`Configs/quickshell/.config/quickshell`, replaced waybar)
- `shell.qml` → `bar/Bar.qml` per screen. Singletons in root: `Theme` (reads `~/.cache/wallust/colors.json`
  live; use `Theme.colors[n]`, `Theme.icon(codepoint)`, `Theme.pick(icons, 0..1)`), `NiriIpc` (qml-niri),
  `Popups` (only one menu open; toggles mako mode `bar-menu` → notifications move bottom-right).
- Shared widgets in `bar/`: `Module` (bar item), `Tooltip` (hover popup), `Popup` (click menu: full-screen
  transparent layer below the bar, since niri has no popup focus grab), `Slider`, `Toggle`, `MenuRow`, `Label`.
- Style: square corners, JetBrainsMono Nerd Font Propo 16px, bar height 40, colors only from `Theme`.
- **New QML files need a quickshell restart** (MOD+ALT+W twice, or `pkill -x qs; qs -d`); edits hot-reload.
- Test without clicking: copy config to scratchpad, inject `Timer { running: true; interval: 1500;
  onTriggered: menu.open = true }`, run `timeout 5 qs -p <copy>/shell.qml`, screenshot with `grim`.
  Check runtime errors with `qs log`.

## niri / system
- niri starts `qs`, awww, vicinae, xwayland-satellite, `swayidle -w before-sleep "gtklock -d"` (lid = suspend).
- Title-only window rules exclude firefox/qutebrowser (page titles triggered `max-width`).
- Run `niri validate` after editing `config.kdl`.
- Hardware: eDP-1 3840x2400 scale 2, `intel_backlight`, CPU temp = hwmon named `coretemp`,
  rfkill `tpacpi_bluetooth_sw` soft-block removes the BT adapter entirely, power-profiles-daemon.
- Prompt: starship, paw symbol U+F1B0 (green ok / red error).

## Conventions
- User commits/pushes straight to `main`; only commit when asked.
- In this shell `ls` is an eza alias: use `/bin/ls`. Login shell is fish.

## Open items
- Untested by real input: Bluetooth pairing (agent), Wi-Fi password field keyboard focus.
- `waybar` package still installed; `~/.dotfiles-sevens` can be deleted.
