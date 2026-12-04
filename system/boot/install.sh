#!/usr/bin/env bash
# Early KMS for the NVIDIA GPU (GTX 1070, nvidia-580xx-dkms).
#
# Without this, plymouth starts on simpledrm and nvidia-drm loads ~5s later from the
# root fs, taking over the framebuffer mid-splash. `plymouth quit` then hangs until its
# 20s timeout, and sddm.service (After=plymouth-quit.service) waits for it, so the
# greeter appears ~26s after boot. Loading nvidia in the initramfs avoids the handover.
#
# Undo: sudo rm /etc/mkinitcpio.conf.d/20-nvidia-early-kms.conf && sudo limine-mkinitcpio
set -euo pipefail
[[ $EUID -eq 0 ]] || { echo "run with sudo" >&2; exit 1; }

conf=/etc/mkinitcpio.conf.d/20-nvidia-early-kms.conf
cat > "$conf" <<'EOF'
# Managed by ~/.config/dotfiles/system/boot/install.sh
MODULES+=(nvidia nvidia_modeset nvidia_uvm nvidia_drm)
EOF
echo "wrote $conf"

# limine-mkinitcpio-hook rebuilds the initramfs and the limine boot entries
if command -v limine-mkinitcpio >/dev/null; then
    limine-mkinitcpio
else
    mkinitcpio -P
fi
