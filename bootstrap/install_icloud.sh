#!/bin/sh

# Install iCloud Notes and Photos on Artix: notes as a folder of Markdown
# files in ~/dox/icloud-notes synced both ways, photos pulled down to
# ~/dox/pix/photos/iCloud Photos. Both share one Apple sign-in, held by
# icloud-sessiond (D-Bus activated, so no init-system support needed).
#
# Upstream is https://github.com/ferdousbhai/icloud-for-omarchy, which targets
# Omarchy: its install.sh trusts a third-party signing key, adds a signed
# pacman repository of prebuilt packages, and enables systemd user timers.
# None of that fits here, so this script does the equivalent itself:
#
#   * It builds from source with makepkg instead of adding the binary
#     repository, so nothing new is trusted. One PKGBUILD builds the whole
#     suite; only icloud (the CLI and the sign-in), icloud-notes and
#     icloud-photos are installed.
#   * Artix runs OpenRC, so the systemd user timers never run. Instead:
#     notes sync on demand (icsync, from .config/shell/aliasrc); photos
#     sync hourly from photosync-loop (started in xinitrc) and on
#     Mod+Shift+S, both through icphotos-sync.
#   * The daemon warns about an expiring sign-in through Omarchy's
#     omarchy-notification-send; .local/bin has a stand-in that sends it
#     to dunst.
#
# Run as your normal user -- makepkg refuses to run as root -- and it will
# ask for sudo where it needs it. Re-running is safe: it pulls and rebuilds.

set -e

repourl="https://github.com/ferdousbhai/icloud-for-omarchy.git"
repodir="$HOME/.local/src/icloud-for-omarchy"

# Build and runtime dependencies, all in Artix's own repos. gnome-keyring
# provides the Secret Service (org.freedesktop.secrets) that holds the
# iCloud cookies and, optionally, the Apple ID password. The sign-in window
# is a Chromium-family browser driven over CDP; brave-bin (from progs.csv)
# is the one found here.
deps="git base-devel rust make gcc sqlite gtk4 glib2 webkitgtk-6.0
	libshumate libadwaita hicolor-icon-theme libsecret gnome-keyring dbus
	xdg-utils"

[ "$(id -u)" -ne 0 ] || {
	echo "Run this as your normal user, not root: makepkg refuses to run as root." >&2
	exit 1
}

echo "Installing dependencies..."
# shellcheck disable=SC2086
sudo pacman -S --needed $deps

echo "Fetching $repourl..."
if [ -d "$repodir/.git" ]; then
	# makepkg rewrites pkgver in the PKGBUILD; drop that before pulling.
	git -C "$repodir" checkout -- packaging
	git -C "$repodir" pull --ff-only
else
	mkdir -p "$(dirname "$repodir")"
	# Full clone, with tags: the PKGBUILD takes the package version from
	# `git describe` and builds from `git archive HEAD`, so a shallow
	# checkout gives a bogus version.
	git clone "$repourl" "$repodir"
fi

echo "Building the iCloud suite..."
cd "$repodir/packaging"
rm -f ./*.pkg.tar.zst
makepkg -f --nocheck

# Before the unified package, the sign-in was its own icloud-session
# package; icloud replaces it, but pacman's --noconfirm will not.
if pacman -Qq icloud-session >/dev/null 2>&1; then
	sudo pacman -Rdd --noconfirm icloud-session
fi
sudo pacman -U --needed icloud-0*.pkg.tar.zst \
	icloud-notes-*.pkg.tar.zst icloud-photos-*.pkg.tar.zst

cat <<'EOT'

Done. To finish, once:

  1. icloud auth sign-in
     Apple ID + password + 2FA in Apple's page; click "Trust". "Keep me
     signed in" is ticked for you: the session lasts ~30 days.
  2. dmenupass "Apple ID password:" | tr -d '\n' | icloud auth password add
     Keeps the password in the keyring, so the daemon renews the session
     by itself (no 2FA while this machine stays trusted).
  3. icloud photos config --library-dir "$HOME/dox/pix/photos/iCloud Photos"
  4. Notes: icsync (or `icloud notes clone` into an empty vault first).

Requires, once per Apple ID (iPhone: Settings -> your name -> iCloud):
Advanced Data Protection OFF and "Access iCloud Data on the Web" ON.
EOT
