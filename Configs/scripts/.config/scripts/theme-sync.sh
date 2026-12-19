#!/bin/bash

set -uo pipefail

sleep 0.8 # let awww set the wallpaper

# Source common utilities if available
if [[ -f "$(dirname "${BASH_SOURCE[0]}")/lib/common.sh" ]]; then
  source "$(dirname "${BASH_SOURCE[0]}")/lib/common.sh"
else
  # Fallback logging functions if common.sh is not available
  log_info() {
    local -r timestamp=$(date '+%Y-%m-%d %H:%M:%S')
    echo -e "\\033[1;34m[$timestamp] INFO: $*\\033[0m" >&2
  }

  log_error() {
    local -r timestamp=$(date '+%Y-%m-%d %H:%M:%S')
    echo -e "\\033[1;31m[$timestamp] ERROR: $*\\033[0m" >&2
  }

  log_success() {
    local -r timestamp=$(date '+%Y-%m-%d %H:%M:%S')
    echo -e "\\033[1;32m[$timestamp] SUCCESS: $*\\033[0m" >&2
  }

  log_warn() {
    local -r timestamp=$(date '+%Y-%m-%d %H:%M:%S')
    echo -e "\\033[1;33m[$timestamp] WARN: $*\\033[0m" >&2
  }

  log_debug() {
    local -r timestamp=$(date '+%Y-%m-%d %H:%M:%S')
    echo -e "\\033[1;36m[$timestamp] DEBUG: $*\\033[0m" >&2
  }

  die() {
    log_error "$*"
    exit 1
  }

  validate_dependencies() {
    local -ra required_deps=("$@")
    local missing_deps=()

    for dep in "${required_deps[@]}"; do
      command -v "$dep" > /dev/null 2>&1 || missing_deps+=("$dep")
    done

    if [[ ${#missing_deps[@]} -gt 0 ]]; then
      die "Missing required dependencies: ${missing_deps[*]}"
    fi
  }
fi

# --- Configuration ---
readonly SCRIPT_NAME="${0##*/}"
readonly WALLPAPERS_DIR="$HOME/Pictures/Wallpapers"
readonly DEFAULT_GTK_THEME="Colloid-Dark"
readonly DEFAULT_ICON_THEME="Colloid-Dark"
readonly THEME_STATE_FILE="$HOME/.cache/theme-sync-state"

# Get theme based on directory and variation
map_to_gtk_theme() {
  local theme_name="$1"
  local variation="$2"

  case "${theme_name}" in
    "catppuccin")
      if [[ "$variation" == "light" ]]; then
        echo "Colloid-Light-Catppuccin"
      else
        echo "Colloid-Dark-Catppuccin"
      fi
      ;;
    "dracula")
      if [[ "$variation" == "light" ]]; then
        echo "Colloid-Light-Dracula"
      else
        echo "Colloid-Dark-Dracula"
      fi
      ;;
    "everforest")
      if [[ "$variation" == "light" ]]; then
        echo "Colloid-Light-Everforest"
      else
        echo "Colloid-Dark-Everforest"
      fi
      ;;
    "gruvbox")
      if [[ "$variation" == "light" ]]; then
        echo "Colloid-Light-Gruvbox"
      else
        echo "Colloid-Dark-Gruvbox"
      fi
      ;;
    "material")
      if [[ "$variation" == "light" ]]; then
        echo "Colloid-Light"
      else
        echo "Colloid-Grey-Dark"
      fi
      ;;
    "nord")
      if [[ "$variation" == "light" ]]; then
        echo "Colloid-Light-Nord"
      else
        echo "Colloid-Dark-Nord"
      fi
      ;;
    "solarized")
      if [[ "$variation" == "light" ]]; then
        echo "Osaka-Light-Solarized"
      else
        echo "Osaka-Dark-Solarized"
      fi
      ;;
    "rose-pine")
      if [[ "$variation" == "light" ]]; then
        echo "Rosepine-Light-Moon"
      else
        echo "Rosepine-Dark-Moon"
      fi
      ;;
    "tokyo-night")
      if [[ "$variation" == "light" ]]; then
        echo "Tokyonight-Light"
      else
        echo "Tokyonight-Dark"
      fi
      ;;
    *)
      log_warn "Unknown theme: $theme_name, using default theme"
      if [[ "$variation" == "light" ]]; then
        echo "Colloid-Light"
      else
        echo "Colloid-Dark"
      fi
      ;;
  esac
}

map_to_icon_theme() {
  local theme_name="$1"
  local variation="$2"

  case "${theme_name}" in
    "catppuccin")
      if [[ "$variation" == "light" ]]; then
        echo "Colloid-Catppuccin-Light"
      else
        echo "Colloid-Catppuccin-Dark"
      fi
      ;;
    "dracula")
      if [[ "$variation" == "light" ]]; then
        echo "Colloid-Dracula-Light"
      else
        echo "Colloid-Dracula-Dark"
      fi
      ;;
    "everforest")
      if [[ "$variation" == "light" ]]; then
        echo "Colloid-Everforest-Light"
      else
        echo "Colloid-Everforest-Dark"
      fi
      ;;
    "gruvbox")
      if [[ "$variation" == "light" ]]; then
        echo "Colloid-Gruvbox-Light"
      else
        echo "Colloid-Gruvbox-Dark"
      fi
      ;;
    "material")
      # Base colloid-dark for material as requested
      if [[ "$variation" == "light" ]]; then
        echo "Colloid-Light"
      else
        echo "Colloid-Dark"
      fi
      ;;
    "nord")
      if [[ "$variation" == "light" ]]; then
        echo "Colloid-Nord-Light"
      else
        echo "Colloid-Nord-Dark"
      fi
      ;;
    "solarized")
      # everforest for osaka (solarized) as requested
      if [[ "$variation" == "light" ]]; then
        echo "Colloid-Everforest-Light"
      else
        echo "Colloid-Everforest-Dark"
      fi
      ;;
    "rose-pine" | "tokyo-night")
      # catppuccin for rose-pine and tokyo-night as requested
      if [[ "$variation" == "light" ]]; then
        echo "Colloid-Catppuccin-Light"
      else
        echo "Colloid-Catppuccin-Dark"
      fi
      ;;
    *)
      log_warn "Unknown theme: $theme_name, using default icon theme"
      if [[ "$variation" == "light" ]]; then
        echo "Colloid-Light"
      else
        echo "Colloid-Dark"
      fi
      ;;
  esac
}

map_to_wallust_theme() {
  local theme_name="$1"
  local variation="$2"

  case "${theme_name}" in
    "catppuccin")
      if [[ "$variation" == "light" ]]; then
        echo "Catppuccin-Latte"
      else
        echo "Catppuccin-Mocha"
      fi
      ;;
    "dracula")
      if [[ "$variation" == "light" ]]; then
        echo "base16-default-light"
      else
        echo "base16-dracula"
      fi
      ;;
    "everforest")
      if [[ "$variation" == "light" ]]; then
        echo "Everforest-Light-Medium"
      else
        echo "Everforest-Dark-Medium"
      fi
      ;;
    "gruvbox")
      if [[ "$variation" == "light" ]]; then
        echo "Gruvbox"
      else
        echo "Gruvbox-Dark"
      fi
      ;;
    "material")
      if [[ "$variation" == "light" ]]; then
        echo "base16-default-light"
      else
        echo "base16-black-metal-funeral"
      fi
      ;;
    "nord")
      if [[ "$variation" == "light" ]]; then
        echo "Nord-Light"
      else
        echo "Nord"
      fi
      ;;
    "solarized")
      if [[ "$variation" == "light" ]]; then
        echo "Solarized-Light"
      else
        echo "Solarized-Dark"
      fi
      ;;
    "rose-pine")
      if [[ "$variation" == "light" ]]; then
        echo "Rosé-Pine-Dawn"
      else
        echo "Rosé-Pine"
      fi
      ;;
    "tokyo-night")
      if [[ "$variation" == "light" ]]; then
        echo "Tokyo-Night-Light"
      else
        echo "Tokyo-Night"
      fi
      ;;
    *)
      log_warn "Unknown theme: $theme_name, using random theme"
      echo "random"
      ;;
  esac
}

# --- Functions ---

detect_theme_from_wallpaper() {
  log_info "Detecting theme from current wallpaper directory"

  local wallpaper_path
  wallpaper_path=$(awww query 2> /dev/null | grep -oP '(?<=image: ).*' | head -n1 | tr -d '\n\r')

  if [[ -z "$wallpaper_path" ]]; then
    die "No wallpaper detected from awww query"
  fi

  if [[ ! -f "$wallpaper_path" ]]; then
    die "Wallpaper file does not exist: $wallpaper_path"
  fi

  log_debug "Found wallpaper: $wallpaper_path"

  local theme_dir
  theme_dir=$(dirname "$wallpaper_path")
  local parent_dir
  parent_dir=$(dirname "$theme_dir")

  local theme_name
  theme_name=$(basename "$parent_dir" | tr '[:upper:]' '[:lower:]')

  local variation
  variation=$(basename "$theme_dir" | tr '[:upper:]' '[:lower:]')

  if [[ "$theme_name" == "osaka" ]]; then
    theme_name="solarized"
  fi

  log_debug "Detected theme: $theme_name, variation: $variation"

  WALLPAPER_PATH="$wallpaper_path"
  WALLPAPER_VARIATION="$variation"
  DETECTED_THEME="$theme_name"

  export WALLPAPER_PATH WALLPAPER_VARIATION
}

check_theme_changed() {
  local -r current_theme="$1"
  local -r current_variation="$2"

  # Create cache directory if it doesn't exist
  mkdir -p "$(dirname "$THEME_STATE_FILE")"

  if [[ ! -f "$THEME_STATE_FILE" ]]; then
    log_info "No previous theme state found, this is first run or cache was cleared"
    return 0 # Theme changed (first run)
  fi

  local previous_theme previous_variation
  read -r previous_theme previous_variation < "$THEME_STATE_FILE"

  if [[ "$current_variation" == "custom" ]]; then
    log_info "Custom theme"
    return 0 # Custom images always generates new theme
  fi

  if [[ "$current_theme" == "$previous_theme" && "$current_variation" == "$previous_variation" ]]; then
    log_info "Theme unchanged: $current_theme ($current_variation)"
    return 1 # Theme did not change
  else
    log_info "Theme changed: $previous_theme ($previous_variation) → $current_theme ($current_variation)"
    return 0 # Theme changed
  fi
}

save_theme_state() {
  local -r theme="$1"
  local -r variation="$2"

  mkdir -p "$(dirname "$THEME_STATE_FILE")"
  echo "$theme $variation" > "$THEME_STATE_FILE"
  log_info "Saved theme state: $theme ($variation)"
}

# Function to set values in INI files
set_ini_value() {
  local -r file="$1"
  local -r section="$2"
  local -r key="$3"
  local -r value="$4"

  [[ -f "$file" ]] || touch "$file"

  if grep -q "^\\[$section\\]" "$file"; then
    if grep -q "^$key=" "$file"; then
      sed -i "/^\\[$section\\]/,/^\\[/ s/^$key=.*/$key=$value/" "$file"
    else
      sed -i "/^\\[$section\\]/a $key=$value" "$file"
    fi
  else
    printf '\\n[%s]\\n%s=%s\\n' "$section" "$key" "$value" >> "$file"
  fi
}

manage_gtk_config() {
  local -r version="$1"
  local -r theme="$2"
  local -r variation="${3:-dark}"
  local -r config_file="$HOME/.config/gtk-$version/settings.ini"

  # Create directory if it doesn't exist
  mkdir -p "$(dirname "$config_file")"

  set_ini_value "$config_file" "Settings" "gtk-theme-name" "$theme"

  # Set prefer-dark-theme based on variation
  if [[ "$variation" == "light" ]]; then
    set_ini_value "$config_file" "Settings" "gtk-application-prefer-dark-theme" "0"
  else
    set_ini_value "$config_file" "Settings" "gtk-application-prefer-dark-theme" "1"
  fi
}

update_xsettingsd() {
  local -r theme="$1"
  local -r icon_theme="$2"
  local -r config_file="$HOME/.config/xsettingsd/xsettingsd.conf"

  # Create directory if it doesn't exist
  mkdir -p "$(dirname "$config_file")"

  # Check if file exists, create it with proper format if it doesn't
  if [[ ! -f "$config_file" ]]; then
    printf 'Net/ThemeName "%s"
Net/IconThemeName "%s"
' "$theme" "$icon_theme" > "$config_file"
  else
    sed -i "s/Net\/ThemeName \".*\"/Net\/ThemeName \"$theme\"/; s/Net\/IconThemeName \".*\"/Net\/IconThemeName \"$icon_theme\"/" "$config_file" 2> /dev/null ||
      log_warn "Failed to update xsettingsd config for theme name"
  fi
}

update_gtk_settings() {
  local -r gtk_theme="$1"
  local -r variation="$2"

  # Set the GTK theme using gsettings
  gsettings set org.gnome.desktop.interface gtk-theme "$gtk_theme" 2> /dev/null || {
    log_warn "Failed to set GTK theme via gsettings, may not be available"
  }

  # Set color scheme based on variation
  if [[ "$variation" == "light" ]]; then
    gsettings set org.gnome.desktop.interface color-scheme "prefer-light" 2> /dev/null || {
      log_warn "Failed to set light color scheme via gsettings"
    }
  else
    gsettings set org.gnome.desktop.interface color-scheme "prefer-dark" 2> /dev/null || {
      log_warn "Failed to set dark color scheme via gsettings"
    }
  fi

  # Force reload of GTK settings for running applications
  if command -v dbus-send > /dev/null 2>&1; then
    dbus-send --session --dest=org.gtk.Settings --type=method_call \
      /org/gtk/Settings org.gtk.Settings.NotifyThemeChange 2> /dev/null || true
  fi

  # Reload xsettingsd if running
  if command -v pgrep > /dev/null 2>&1 && command -v pkill > /dev/null 2>&1; then
    if pgrep -x xsettingsd > /dev/null; then
      pkill -HUP xsettingsd
    fi
  else
    log_warn "pgrep/pkill not available, skipping xsettingsd reload"
  fi
}

manage_symlinks() {
  local -r theme="$1"
  local target_dir=""

  # Find theme directory
  local -ra theme_paths=(
    "$HOME/.themes/$theme"
    "$HOME/.local/share/themes/$theme"
    "/usr/share/themes/$theme"
  )

  for path in "${theme_paths[@]}"; do
    if [[ -d "$path" ]]; then
      target_dir="$path"
      break
    fi
  done

  [[ -n "$target_dir" ]] || {
    log_warn "Theme assets not found: $theme, skipping symlinks"
    return 1
  }

  # Create symlinks for GTK 4.0
  local -r gtk4_dir="$HOME/.config/gtk-4.0"
  mkdir -p "$gtk4_dir"

  declare -A links=(
    ["$gtk4_dir/gtk.css"]="gtk-4.0/gtk.css"
    ["$gtk4_dir/gtk-dark.css"]="gtk-4.0/gtk-dark.css"
    ["$gtk4_dir/assets"]="gtk-4.0/assets"
  )

  # Create symlinks
  for link in "${!links[@]}"; do
    local target="$target_dir/${links[$link]}"
    [[ -e "$target" ]] || continue

    mkdir -p "$(dirname "$link")"
    ln -sf "$target" "$link" && log_info "Created symlink: ${link##*/}"
  done
}

set_gtk_theme() {
  local -r gtk_theme="$1"
  local -r variation="${2:-dark}"
  local -r icon_theme="${3:-$DEFAULT_ICON_THEME}"

  log_info "Setting GTK theme to: $gtk_theme"

  # Check if theme directory exists
  local theme_found=0
  local -ra theme_paths=(
    "$HOME/.themes/$gtk_theme"
    "$HOME/.local/share/themes/$gtk_theme"
    "/usr/share/themes/$gtk_theme"
  )

  for path in "${theme_paths[@]}"; do
    if [[ -d "$path" ]]; then
      theme_found=1
      break
    fi
  done

  if [[ $theme_found -eq 0 ]]; then
    log_warn "GTK theme not found: $gtk_theme, skipping theme change"
    return
  fi

  # Apply theme through multiple methods to ensure coverage
  update_gtk_settings "$gtk_theme" "$variation"
  manage_gtk_config "3.0" "$gtk_theme" "$variation"
  manage_gtk_config "4.0" "$gtk_theme" "$variation"
  manage_symlinks "$gtk_theme"
  update_xsettingsd "$gtk_theme" "$icon_theme"

  log_success "GTK theme set to: $gtk_theme with comprehensive configuration"
}

set_icon_theme() {
  local -r icon_theme="$1"

  log_info "Setting icon theme to: $icon_theme"

  # Check if icon theme directory exists
  local theme_found=0
  local -ra icon_theme_paths=(
    "$HOME/.icons/$icon_theme"
    "$HOME/.local/share/icons/$icon_theme"
    "/usr/share/icons/$icon_theme"
  )

  for path in "${icon_theme_paths[@]}"; do
    if [[ -d "$path" ]]; then
      theme_found=1
      break
    fi
  done

  if [[ $theme_found -eq 0 ]]; then
    log_warn "Icon theme not found: $icon_theme, skipping icon theme change"
    return
  fi

  # Set the icon theme
  gsettings set org.gnome.desktop.interface icon-theme "$icon_theme" || {
    log_warn "Failed to set icon theme, gsettings may not be available"
  }

  # Qt apps (Dolphin) take their icon theme from qt6ct, not gsettings
  local -r qt6ct_conf="$HOME/.config/qt6ct/qt6ct.conf"
  [[ -f "$qt6ct_conf" ]] && sed -i --follow-symlinks "s/^icon_theme=.*/icon_theme=$icon_theme/" "$qt6ct_conf"

  log_success "Icon theme set to: $icon_theme"
}

run_wallust_theme() {
  local -r wallust_theme="$1"
  local -r wallpaper_path="$2"

  log_info "Running wallust with theme: $wallust_theme for wallpaper: $wallpaper_path"

  if [[ "$wallust_theme" == "random" ]]; then
    # Just run wallust on the wallpaper without a specific theme if unknown
    log_info "Running wallust in auto mode for: $wallpaper_path"
    if ! wallust run "$wallpaper_path" --dynamic-threshold 2> /dev/null; then
      log_warn "Wallust theme generation failed, continuing..."
    else
      log_success "Wallust theme generation completed"
    fi
  else
    # Try to apply the specific theme if available
    log_info "Applying specific wallust theme: $wallust_theme"
    if ! wallust theme "$wallust_theme" 2> /dev/null; then
      log_warn "Specific wallust theme failed, falling back to auto-generation for: $wallpaper_path"
      # Fallback to running wallust on the wallpaper directly
      if ! wallust run "$wallpaper_path" --dynamic-threshold 2> /dev/null; then
        log_warn "Wallust generation failed completely, continuing..."
      else
        log_success "Wallust fallback theme generation completed"
      fi
    else
      log_success "Wallust specific theme applied: $wallust_theme"
    fi
  fi
}

update_niri_config() {
  local -r niri_colors_file="$HOME/.config/niri/colors.kdl"
  local -r wallust_colors_file="$HOME/.cache/wallust/colors.json"

  if [[ ! -f "$wallust_colors_file" ]]; then
    log_warn "Wallust color cache not found, skipping niri config update"
    return
  fi

  local background_color
  background_color=$(jq -r '.special.background' "$wallust_colors_file")
  local foreground_color
  foreground_color=$(jq -r '.special.foreground' "$wallust_colors_file")

  if [[ -z "$background_color" ]]; then
    log_warn "Could not extract background color from wallust cache"
    return
  fi

  log_info "Updating niri config with background color: $background_color"

  # config.kdl includes this file last (optional, gitignored), so it overrides the default colors
  printf '// Generated by theme-sync.sh\nlayout {\n    focus-ring {\n        active-color "%s"\n    }\n    insert-hint {\n        color "%s"\n    }\n}\n' \
    "$foreground_color" "$background_color" > "$niri_colors_file"

  log_success "Niri config updated successfully"
}

update_vscode_theme() {
  local -r vscode_settings_file="$HOME/.config/Code/User/settings.json"
  local theme

  if [[ ! -f "$vscode_settings_file" ]]; then
    log_warn "VSCode settings file not found, skipping theme update"
    return
  fi

  if [[ "$WALLPAPER_VARIATION" == "light" ]]; then
    theme="Wallust-Bordered-Light"
  else
    theme="Wallust-Bordered-Dark"
  fi

  log_info "Updating VSCode theme to: $theme"

  if ! sed -i "s/\"workbench.colorTheme\": \".*\"/\"workbench.colorTheme\": \"$theme\"/" "$vscode_settings_file"; then
    log_error "Failed to update VSCode theme with sed"
    return 1
  fi

  log_success "VSCode theme updated successfully"
}

update_noctalia_theme() {
  local -r variation="$1"
  local -r wallust_colors_file="$HOME/.cache/wallust/colors.json"
  local -r palette_name="wallust"
  local -r palette_file="$HOME/.config/noctalia/palettes/$palette_name.json"

  if [[ ! -f "$wallust_colors_file" ]]; then
    log_warn "Wallust color cache not found, skipping noctalia theme update"
    return
  fi

  local mode="dark"
  [[ "$variation" == "light" ]] && mode="light"

  log_info "Writing noctalia palette ($mode) to: $palette_file"
  mkdir -p "$(dirname "$palette_file")"

  # Noctalia custom palette (version 2). The same colors go under "dark" and "light" so whichever
  # mode noctalia is in shows the wallust palette; surfaces are mixed from background/foreground,
  # so they work for both dark and light wallust themes.
  if ! jq '
    def hex2int: ascii_downcase | explode | map(if . >= 97 then . - 87 else . - 48 end) | .[0] * 16 + .[1];
    def rgb: ltrimstr("#") | [.[0:2], .[2:4], .[4:6]] | map(hex2int);
    def hex: [(. / 16 | floor), (. % 16)] | map(if . < 10 then 48 + . else 87 + . end) | implode;
    def mix($a; $b; $t): [($a | rgb), ($b | rgb)] | transpose
      | map(.[0] + (.[1] - .[0]) * $t | round | hex) | "#" + join("");

    .special as $s | .colors as $c |
    {
      primary: $c.color4, on_primary: $s.background,
      secondary: $c.color2, on_secondary: $s.background,
      tertiary: $c.color5, on_tertiary: $s.background,
      error: $c.color1, on_error: $s.background,
      surface: $s.background, on_surface: $s.foreground,
      surface_container: mix($s.background; $s.foreground; 0.08),
      on_surface_variant: mix($s.foreground; $s.background; 0.2),
      outline_variant: mix($s.background; $s.foreground; 0.3),
      shadow: "#000000",
      hover: $c.color12, on_hover: $s.background,
      terminal: {
        normal: { black: $c.color0, red: $c.color1, green: $c.color2, yellow: $c.color3,
                  blue: $c.color4, magenta: $c.color5, cyan: $c.color6, white: $c.color7 },
        bright: { black: $c.color8, red: $c.color9, green: $c.color10, yellow: $c.color11,
                  blue: $c.color12, magenta: $c.color13, cyan: $c.color14, white: $c.color15 },
        foreground: $s.foreground, background: $s.background,
        selection_fg: $s.background, selection_bg: $s.foreground,
        cursor_text: $s.background, cursor: $s.cursor
      }
    } as $p | { version: 2, dark: $p, light: $p }
  ' "$wallust_colors_file" > "$palette_file.tmp"; then
    rm -f "$palette_file.tmp"
    log_warn "Failed to build noctalia palette"
    return
  fi
  mv "$palette_file.tmp" "$palette_file"

  if ! pgrep -x noctalia > /dev/null; then
    log_warn "noctalia not running, palette written but not applied"
    return
  fi

  noctalia msg theme-mode-set "$mode" > /dev/null || log_warn "Failed to set noctalia theme mode"
  noctalia msg color-scheme-set custom "$palette_name" > /dev/null || log_warn "Failed to set noctalia color scheme"
  log_success "Noctalia colors updated"
}

update_firefox_theme() {
  local -r variation="$1"

  # Pywalfox (python-pywalfox + the Pywalfox Firefox extension) themes Firefox from ~/.cache/wal/colors.json,
  # which wallust writes (template "pywalfox"). The extension must be installed for the update to land.
  if ! command -v pywalfox > /dev/null 2>&1; then
    log_warn "pywalfox not found, skipping Firefox theme update"
    return
  fi

  local mode="dark"
  [[ "$variation" == "light" ]] && mode="light"

  pywalfox "$mode" > /dev/null 2>&1 || log_warn "Failed to set pywalfox $mode mode"
  pywalfox update > /dev/null 2>&1 || log_warn "Failed to update Firefox colors (is the Pywalfox extension installed?)"
  log_success "Firefox colors updated"
}

update_noctalia_wallpaper() {
  local -r wallpaper_path="$1"
  local -r lock_file="$HOME/.config/noctalia/lockscreen-wallpaper.toml"

  # awww draws the desktop ([wallpaper] enabled = false in noctalia), so the lock screen needs an explicit
  # image: noctalia merges every *.toml in its config dir and reloads when this file changes.
  mkdir -p "$(dirname "$lock_file")"
  printf '# Generated by theme-sync.sh\n[lockscreen]\nwallpaper = "%s"\n' "$wallpaper_path" > "$lock_file.tmp" &&
    mv "$lock_file.tmp" "$lock_file" || log_warn "Failed to write noctalia lock screen wallpaper"
}

main() {
  log_info "Starting dynamic theme synchronization"

  # Validate dependencies
  validate_dependencies "awww" "wallust" "jq" "sed" "grep" "head" "tr"

  # Detect theme from current wallpaper
  detect_theme_from_wallpaper

  local detected_theme="${DETECTED_THEME:-}"
  local wallpaper_path="${WALLPAPER_PATH:-}"
  local wallpaper_variation="${WALLPAPER_VARIATION:-}"

  if [[ -z "$detected_theme" ]]; then
    die "Unable to determine theme from current wallpaper"
  fi

  if [[ -z "$wallpaper_path" || ! -f "$wallpaper_path" ]]; then
    die "Wallpaper file does not exist: ${wallpaper_path:-unknown}"
  fi

  if [[ -z "$wallpaper_variation" ]]; then
    die "Unable to determine wallpaper variation"
  fi

  log_info "Detected theme: $detected_theme, variation: $wallpaper_variation"

  # Lock screen background follows every wallpaper change, even when the theme stays the same
  command -v noctalia > /dev/null 2>&1 && update_noctalia_wallpaper "$wallpaper_path"

  # Check if theme/variation changed
  local theme_changed=0
  if check_theme_changed "$detected_theme" "$wallpaper_variation"; then
    theme_changed=1
  fi

  # Map to appropriate themes using both theme and variation
  local gtk_theme
  gtk_theme=$(map_to_gtk_theme "$detected_theme" "$wallpaper_variation")

  local icon_theme
  icon_theme=$(map_to_icon_theme "$detected_theme" "$wallpaper_variation")

  local wallust_theme
  wallust_theme=$(map_to_wallust_theme "$detected_theme" "$wallpaper_variation")

  # Only apply themes if theme/variation changed
  if [[ $theme_changed -eq 1 ]]; then
    set_gtk_theme "$gtk_theme" "$wallpaper_variation" "$icon_theme"
    set_icon_theme "$icon_theme"
    run_wallust_theme "$wallust_theme" "$wallpaper_path"
    update_niri_config
    update_vscode_theme

    if command -v vicinae > /dev/null 2>&1; then
      vicinae theme set wallust || log_warn "Failed to set vicinae theme"
    else
      log_warn "vicinae not found, skipping vicinae theme update"
    fi

    if command -v noctalia > /dev/null 2>&1; then
      update_noctalia_theme "$wallpaper_variation"
    else
      log_warn "noctalia not found, skipping bar/notification theme update"
    fi

    update_firefox_theme "$wallpaper_variation"

    save_theme_state "$detected_theme" "$wallpaper_variation"

    log_success "Dynamic theme synchronization completed successfully"
    send_notification "Theme Manager" "Theme Synchronization Complete" "" "normal" "preferences-desktop-theme"
  else
    log_info "Theme unchanged, skipping all theming operations"
    log_success "Wallpaper applied, no theme changes needed"
  fi
}

if [[ "${BASH_SOURCE[0]}" == "${0}" ]]; then
  main "$@"
fi

