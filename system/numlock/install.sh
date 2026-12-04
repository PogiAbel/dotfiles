#!/usr/bin/env bash
# Turn NumLock on at boot: SDDM greeter + Linux TTYs. Run with sudo.
# (The niri session itself uses `input { keyboard { numlock } }` in machine.kdl.)
set -euo pipefail

install -d /etc/sddm.conf.d
cat > /etc/sddm.conf.d/20-numlock.conf <<CONF
[General]
Numlock=on
CONF

# getty@ drop-in: set the NumLock flag on each TTY before agetty starts.
install -d /etc/systemd/system/getty@.service.d
cat > /etc/systemd/system/getty@.service.d/numlock.conf <<'CONF'
[Service]
ExecStartPre=/bin/sh -c 'setleds -D +num < /dev/%I'
CONF
systemctl daemon-reload

echo "NumLock enabled for SDDM (next greeter start) and TTYs (next getty start / reboot)."
