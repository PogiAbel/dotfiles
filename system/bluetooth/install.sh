#!/usr/bin/env bash
# Keep Bluetooth powered OFF at boot (run with sudo).
# Sets [Policy] AutoEnable=false in /etc/bluetooth/main.conf so bluetoothd leaves
# the controller unpowered at start (and when a dongle is plugged in). The adapter
# stays present and unblocked, so noctalia / bluetoothctl can power it on later.
# (rfkill-blocking tpacpi_bluetooth_sw would remove the adapter entirely.)
# bluez has no main.conf.d: the file is edited in place; pacman keeps it on
# upgrades (backup file, new defaults land in main.conf.pacnew).
set -euo pipefail
[[ $EUID -eq 0 ]] || { echo "run with sudo" >&2; exit 1; }

conf=/etc/bluetooth/main.conf
[[ -f $conf ]] || { echo "$conf not found (is bluez installed?)" >&2; exit 1; }
cp -n "$conf" "$conf.bak"

if grep -qE '^\s*#?\s*AutoEnable\s*=' "$conf"; then
  sed -i -E 's/^\s*#?\s*AutoEnable\s*=.*/AutoEnable=false/' "$conf"
elif grep -q '^\[Policy\]' "$conf"; then
  sed -i '/^\[Policy\]/a AutoEnable=false' "$conf"
else
  printf '\n[Policy]\nAutoEnable=false\n' >> "$conf"
fi
grep -n '^AutoEnable' "$conf"

systemctl restart bluetooth
sleep 1
bluetoothctl show | grep -E 'Powered|PowerState' || true
