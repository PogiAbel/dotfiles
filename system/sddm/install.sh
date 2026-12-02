#!/usr/bin/env bash
# Install the catppuccin-glass SDDM theme system-wide and select it. Run with sudo.
set -euo pipefail
src="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)/catppuccin-glass"
install -d /usr/share/sddm/themes/catppuccin-glass
cp -r "$src"/. /usr/share/sddm/themes/catppuccin-glass/
install -d /etc/sddm.conf.d
cat > /etc/sddm.conf.d/10-theme.conf <<CONF
[Theme]
Current=catppuccin-glass

CONF
echo "Installed. Preview: sddm-greeter-qt6 --test-mode --theme /usr/share/sddm/themes/catppuccin-glass"
