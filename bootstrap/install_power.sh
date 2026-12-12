#!/bin/sh
# Install system-side power settings for the Framework 13 (Artix/OpenRC).
# Run as root:  sudo sh bootstrap/install_power.sh
#
# Installs TLP, copies the power files from bootstrap/rootfs onto /, starts TLP, and rebuilds
# dwmblocks. The Wi-Fi driver options need a reboot (or module reload).

set -e
[ "$(id -u)" = 0 ] || { echo "run as root" >&2; exit 1; }

rootfs="$(cd "$(dirname "$0")" && pwd)/rootfs"
[ -d "$rootfs" ] || { echo "missing $rootfs" >&2; exit 1; }

pacman -S --needed --noconfirm tlp tlp-openrc >/dev/null

# Only the power files; the rest of rootfs is a reference copy of /etc.
install -Dm644 "$rootfs/etc/modprobe.d/iwlwifi-power.conf" /etc/modprobe.d/iwlwifi-power.conf
install -Dm644 "$rootfs/etc/tlp.d/10-framework.conf" /etc/tlp.d/10-framework.conf
install -Dm755 "$rootfs/etc/local.d/chargelimit.start" /etc/local.d/chargelimit.start
rc-update add local default 2>/dev/null || true

# Charge limit (LIMIT in local.d/chargelimit.start), now and at every boot. Needs fw-ectool-git from the AUR (yay -S fw-ectool-git).
if command -v ectool >/dev/null; then
	sh /etc/local.d/chargelimit.start && echo "charge limit: $(ectool fwchargelimit 2>/dev/null)"
else
	echo "fw-ectool not installed; charge limit not set (yay -S fw-ectool-git, then re-run)" >&2
fi

# Remove the pre-TLP hand-rolled versions of the same settings, if present.
rm -f /etc/udev/rules.d/60-power.rules /etc/local.d/power.start /usr/local/bin/powerprofile
udevadm control --reload

rc-update add tlp default 2>/dev/null || true
rc-service tlp restart
tlp start >/dev/null

# Rebuild dwmblocks if its source is checked out (config lives in ~/.config/headers).
user=${SUDO_USER:-$(logname 2>/dev/null)}
src="/home/$user/.local/src/dwmblocks"
if [ -n "$user" ] && [ -f "$src/Makefile" ]; then
	su "$user" -c "make -C '$src'" && make -C "$src" install
fi

echo "done. wifi driver options apply after reboot."
