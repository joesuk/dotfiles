#!/bin/sh

# Install icloud-notes -- Apple/iPhone Notes as a folder of Markdown files in
# ~/dox/icloud-notes, synced both ways with iCloud -- on Artix.
#
# Upstream is https://github.com/ferdousbhai/icloud-for-omarchy, which targets
# Omarchy: its install.sh trusts a third-party signing key, adds a signed
# pacman repository of prebuilt packages, and enables systemd user timers.
# Two of those do not fit here, so this script does the equivalent itself:
#
#   * It builds from source with makepkg instead of adding the binary
#     repository, so nothing new is trusted and the build is reproducible
#     from the dotfiles.
#   * Artix runs OpenRC, so the icloud-notes-background.timer systemd user
#     unit in the package never runs -- and nothing replaces it: syncing is
#     on demand through the icsync alias, like the gdrive ones. The app
#     still syncs itself whenever its window is open; that is upstream's
#     behaviour and has no setting.
#
# Only Notes is built: icloud-session (the Apple sign-in shared by all the
# iCloud apps, a D-Bus activated service, so no init-system support needed)
# and icloud-notes (the Qt app plus its Rust sync engine). Photos, Find My
# and Reminders are left out.
#
# Run as your normal user -- makepkg refuses to run as root -- and it will
# ask for sudo where it needs it. Re-running is safe: it pulls and rebuilds.

set -e

repourl="https://github.com/ferdousbhai/icloud-for-omarchy.git"
repodir="$HOME/.local/src/icloud-for-omarchy"

# Build and runtime dependencies, all in Artix's own repos. gnome-keyring
# provides the Secret Service (org.freedesktop.secrets) that icloud-session
# stores the iCloud cookies in, rather than in plaintext. gst-plugins-good is
# only an optdepend of webkitgtk-6.0, but without its autoaudiosink the
# sign-in window's web process crashes and the window stays blank white.
deps="git base-devel rust cargo make gcc sqlite gtk4 glib2 webkitgtk-6.0
	qt6-base qt6-declarative hicolor-icon-theme libsecret gnome-keyring dbus
	gst-plugins-good"

[ "$(id -u)" -ne 0 ] || {
	echo "Run this as your normal user, not root: makepkg refuses to run as root." >&2
	exit 1
}

echo "Installing dependencies..."
# shellcheck disable=SC2086
sudo pacman -S --needed $deps

echo "Fetching $repourl..."
if [ -d "$repodir/.git" ]; then
	git -C "$repodir" pull --ff-only
else
	mkdir -p "$(dirname "$repodir")"
	# Full clone, with tags: the PKGBUILDs take the package version from
	# `git describe` against their own session-v*/notes-v* tags, and build
	# from `git archive HEAD`, so a shallow checkout gives a bogus version.
	git clone "$repourl" "$repodir"
fi

# icloud-session first: icloud-notes depends on it, so makepkg needs it
# installed before it will build Notes.
for pkg in icloud-session icloud-notes; do
	echo "Building and installing $pkg..."
	(cd "$repodir/packaging/$pkg" && makepkg -si --needed --noconfirm)
done

cat <<'EOT'

Done. Notes is installed:

  * Launch it from dmenu as "icloud-notes", or run `icloud-notes`.
  * First run opens "Link your Apple Notes" -- press "Clone my notes". If this
    machine is not signed in to iCloud yet, icloud-session opens Apple's own
    sign-in page. Use your Apple ID and password rather than the iPhone QR
    code, tick "Keep me signed in", and click "Trust": that lasts ~30 days,
    while a QR sign-in lapses within hours.
  * Your notes land in ~/dox/icloud-notes, one Markdown file per note
    (ICLOUD_NOTES_VAULT in .zprofile; the default would be ~/Documents).
  * Nothing syncs in the background. Sync on demand with `icsync`
    (`icsyncn` to see what a push would send), from .config/shell/aliasrc.
    The app does sync itself while its window is open, though.

Requires, once per Apple ID (iPhone: Settings -> your name -> iCloud):
Advanced Data Protection OFF and "Access iCloud Data on the Web" ON.
Nothing outside Apple's own apps can read your notes otherwise.
EOT
