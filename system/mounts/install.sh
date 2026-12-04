#!/usr/bin/env bash
# Auto-mount the data drives at boot via /etc/fstab (run with sudo).
#   sdb1 "1,8 HDD" (btrfs) -> /mnt/HDD
#   sdc2 "Games"   (ntfs)  -> /mnt/Games  (kernel ntfs3 driver)
# nofail + short device timeout: boot never hangs if a drive is missing.
set -euo pipefail
[[ $EUID -eq 0 ]] || { echo "run with sudo" >&2; exit 1; }

user=${SUDO_USER:-abel}
uid=$(id -u "$user"); gid=$(id -g "$user")

lines=(
  "UUID=297c15be-a858-40c5-a97f-5ce994ef30e5 /mnt/HDD   btrfs defaults,noatime,compress=zstd,nofail,x-systemd.device-timeout=10s 0 0"
  "UUID=F454DB1054DAD488                     /mnt/Games ntfs3 uid=$uid,gid=$gid,umask=022,noatime,nofail,x-systemd.device-timeout=10s 0 0"
)

mkdir -p /mnt/HDD /mnt/Games
cp -n /etc/fstab /etc/fstab.bak
for l in "${lines[@]}"; do
  uuid=${l%% *}
  grep -q "^$uuid " /etc/fstab || { printf '%s\n' "$l" >> /etc/fstab; echo "added: $l"; }
done

systemctl daemon-reload
mount /mnt/HDD
mount /mnt/Games
# btrfs keeps real ownership: make the HDD root writable by the user
chown "$uid:$gid" /mnt/HDD
findmnt /mnt/HDD /mnt/Games
