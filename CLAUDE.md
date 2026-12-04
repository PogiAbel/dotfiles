# Dotfiles context (CachyOS + niri; ThinkPad laptop + NVIDIA desktop)

## Branches (one per machine)
- `main` = shared base, never checked out on a machine. `laptop` and `desktop` branch from it.
- Shared change: commit on `main`, then `git checkout laptop && git merge main` (same for `desktop`).
  Machine-only change: commit on that machine's branch. Never merge `laptop`/`desktop` into `main` or each other.
- niri: `config.kdl` (shared) ends with `include optional=true "machine.kdl"`; `machine.kdl` exists only on the
  branches (outputs, xkb `layout`, numlock, GPU env). laptop: eDP-1, `us,hu`, Intel VA-API env. desktop: `hu,us`, numlock.
- laptop only: low-battery-notify (script + user service, enabled in install.sh), noctalia/fastfetch battery widget.
- desktop only: `weir.service` (user, linked by tuckr), `system/boot`, `system/mounts`, `system/numlock`.
- `fish/lad/setup.md` (context for the `lad` fish function) is shared and describes both machines.

## Layout
- Repo lives at `~/.config/dotfiles` (tuckr requires this path). `Configs/<pkg>/` mirrors `$HOME`;
  `~/.config/<pkg>` are tuckr symlinks into the repo, so editing the repo edits the live config.
- New package: create `Configs/<pkg>/.config/<pkg>/...`, then `tuckr add <pkg>` (it prints harmless
  "No such file" errors; check with `readlink -e`).
- `install.sh`: fresh-install bootstrap (pacman + paru lists in `packages/`, GTK/icon themes,
  backup `~/.config`, `tuckr add -f '*'`, services, fish). Run it from the machine's branch.
  Keep `packages/pacman.txt` / `aur.txt` in sync when adding dependencies (desktop packages only).
- `system/` holds files that live outside `$HOME` (not tuckr): `system/sddm/catppuccin-glass` is the
  SDDM login theme (Qt6 QML), installed by `sudo system/sddm/install.sh`; preview with
  `sddm-greeter-qt6 --test-mode --theme system/sddm/catppuccin-glass`.
- desktop: `system/mounts/install.sh` (sudo) adds fstab entries: "1,8 HDD" btrfs → `/mnt/HDD`, "Games" NTFS (ntfs3) → `/mnt/Games`,
  both `nofail` so boot never hangs on a missing drive.
- `system/bluetooth/install.sh` (sudo) sets `[Policy] AutoEnable=false` in `/etc/bluetooth/main.conf`:
  BT is unpowered at boot but the adapter stays (not rfkill), so noctalia can turn it on.
- desktop: `system/boot/install.sh` (sudo): early KMS for the NVIDIA desktop GPU (`MODULES+=(nvidia ...)` drop-in, rebuilds
  via `limine-mkinitcpio`). Without it plymouth (simpledrm) hangs on the nvidia-drm handover, `plymouth-quit`
  times out after 20s and SDDM (After=plymouth-quit) shows up ~26s after boot.
- desktop: NumLock on at boot: niri `keyboard { numlock }` in `machine.kdl`; `system/numlock/install.sh` (sudo) writes
  `/etc/sddm.conf.d/20-numlock.conf` (`Numlock=on`) and a `getty@.service.d` drop-in running `setleds -D +num`.
- Originally based on saatvik333/niri-dotfiles (`~/.dotfiles-sevens`, now only a backup).

## Theming pipeline
- MOD+W → `scripts/bgselector.sh` (rofi) → awww → `scripts/theme-sync.sh` → wallust.
- Wallpapers in `Pictures/Wallpapers/<Theme>/<Dark|Light>/`; `custom/` always regenerates colors from the image.
- wallust **generates** kitty `colors.conf`, mako `config`, rofi colors, zathurarc, vicinae, gtk colors:
  edit `Configs/wallust/.config/wallust/templates/*` AND the generated file (or the change is lost on next wallpaper).
- theme-sync builds `~/.config/noctalia/palettes/wallust.json` (Noctalia palette v2) from
  `~/.cache/wallust/colors.json` with jq, then `noctalia msg theme-mode-set dark|light` +
  `color-scheme-set custom wallust` (re-setting the same name reloads the file; it is gitignored).
- theme-sync writes `~/.config/noctalia/lockscreen-wallpaper.toml` (`[lockscreen] wallpaper = <awww image>`, not in
  the repo; noctalia merges every *.toml in its config dir) on every wallpaper change, even same theme.
  `wallpaper = ""` would reuse noctalia's own (disabled) wallpaper layer: black lock screen.
- Qt/Dolphin: niri sets `QT_QPA_PLATFORMTHEME=qt6ct` (Fusion); wallust writes the qt6ct palette
  (`qt6ct/colors/wallust.conf`) and `~/.config/kdeglobals` (KDE color groups, untracked); theme-sync seds qt6ct `icon_theme`.
- theme-sync writes niri `colors.kdl` (focus-ring active-color = foreground, insert-hint color = background),
  included last by `config.kdl`.
- Generated color files (kitty, mako, rofi, zathura, qt6ct palette, niri `colors.kdl`) are gitignored: they differ
  per machine. A fresh install has none until the first MOD+W wallpaper pick.

## Noctalia (`Configs/noctalia/.config/noctalia/config.toml`, replaced the custom quickshell bar)
- Provides bar, notifications and polkit agent (`[shell] polkit_agent = true`); mako/polkit-gnome are not started.
- `[wallpaper] enabled = false`: awww owns the wallpaper. Settings-UI changes go to the state-dir
  `settings.toml`, not this file. Validate with `noctalia config validate <file>`, reload with `noctalia msg config-reload`.
- Session-menu logout is overridden to `niri msg action quit --skip-confirmation`: noctalia's default
  terminates the logind session, killing sddm-helper, and SDDM never restarts the greeter (black screen).
- Control from niri binds with `noctalia msg ...` (see `noctalia msg --help`). MOD+ALT+W toggles it.
- Vicinae `power:logout` gets the same override via `providers.power.entrypoints.logout.preferences.customProgram`
  in `Configs/vicinae/.config/vicinae/settings.json`.

## niri / system
- niri starts `noctalia`, awww, vicinae, xwayland-satellite. Noctalia locks before suspend
  (`[lockscreen] lock_before_suspend`, lid = suspend); lock manually with `noctalia msg session lock`.
- File manager is Dolphin only: nautilus removed with `pacman -Rdd` (hard dep of xdg-desktop-portal-gnome);
  `Configs/xdg-desktop-portal/.../niri-portals.conf` routes FileChooser to the GTK portal.
- Text files open in nvim via `nvim-kitty.desktop` (`Configs/applications`, `kitty -e nvim`):
  `scripts/nvim-default.sh` sets it default for text/* + sub-classes of text/plain + aliases (not HTML) in `~/.config/mimeapps.list`.
- Title-only window rules exclude firefox/qutebrowser (page titles triggered `max-width`).
- Run `niri validate` after editing `config.kdl`.
- laptop hardware: eDP-1 3840x2400 scale 2, `intel_backlight`, CPU temp = hwmon named `coretemp`,
  rfkill `tpacpi_bluetooth_sw` soft-block removes the BT adapter entirely, power-profiles-daemon.
- Prompt: starship, paw symbol U+F1B0 (green ok / red error).

## Conventions
- User commits/pushes straight to `main`; only commit when asked.
- In this shell `ls` is an eza alias: use `/bin/ls`. Login shell is fish.

## Open items
- Untested by real input: Bluetooth pairing (agent), Wi-Fi password field keyboard focus.
