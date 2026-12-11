#!/bin/sh
# Toggle whichever external monitor is currently plugged in.
#
#   monitor_toggle.sh        toggle (on if off, off if on)
#   monitor_toggle.sh on     force on
#   monitor_toggle.sh off    force off
#
# Unlike samsung.sh / benq.sh / work_monitor.sh this does not hardcode the
# output name or the mode: it finds the first connected non-laptop output,
# enables it at its preferred mode (xrandr --auto) to the right of the laptop
# panel, and decides on/off from the real xrandr state instead of a toggle
# file. The toggle file is still kept in sync so the old scripts don't get
# confused if you use them afterwards.

INTERNAL=eDP-1
TOGGLE=$HOME/.config/.toggle_s
# X11 has one global DPI (Xft.dpi 192 for the laptop's ~200dpi panel), so a
# ~93dpi external monitor gets everything rendered ~2x too big. Scaling the
# external output up gives it a bigger virtual framebuffer, so things shrink.
# 2x2 would match the laptop's physical text size exactly; 1.5 is a compromise
# that stays sharper. Override per run: SCALE=1x1 monitor_toggle.sh on
# Keep the scaled width a multiple of 8: 1.25x on a 3440-wide panel gives 4300
# and the root wallpaper renders with a diagonal shear (stride padding); 1.2x
# gives 4128 and is fine. 1x, 1.5x also fine.
SCALE=${SCALE:-1.2x1.2}

query=$(xrandr --query)

# First connected output that isn't the laptop panel.
ext=$(printf '%s\n' "$query" | awk -v i="$INTERNAL" '$2 == "connected" && $1 != i { print $1; exit }')

# Non-laptop outputs currently driving a mode, i.e. with a geometry like
# "DP-3 connected 3840x1620+2256+0". After a cable is yanked xrandr reports
# "DP-3 disconnected 3840x1620+2256+0": still active, so still counts.
active=$(printf '%s\n' "$query" | awk -v i="$INTERNAL" \
    '$1 != i && / (dis)?connected( primary)? [0-9]+x[0-9]+\+/ { print $1 }')

# Every output except the laptop panel and $ext gets --off (mirrors the old scripts).
offargs=$(printf '%s\n' "$query" | awk -v i="$INTERNAL" -v e="$ext" \
    '/connected/ && $1 != i && $1 != e { printf "--output %s --off ", $1 }')

case "$1" in
    on)  want=on ;;
    off) want=off ;;
    *)   if [ -n "$active" ]; then want=off      # something external is on: turn it off
         elif [ -n "$ext" ]; then want=on        # plugged in but off: turn it on
         else want=off; fi ;;                    # nothing plugged in: just clean up
esac

if [ "$want" = on ]; then
    [ -n "$ext" ] || { notify-send "🖥️ No external monitor connected."; exit 1; }
    # shellcheck disable=SC2086
    xrandr --output "$INTERNAL" --primary --auto --pos 0x0 --rotate normal \
           --output "$ext" --auto --right-of "$INTERNAL" --rotate normal --scale "$SCALE" \
           $offargs || { notify-send "🖥️ xrandr failed enabling $ext"; exit 1; }
    touch "$TOGGLE"
    setbg && notify-send "🖥️ $ext enabled"
else
    # shellcheck disable=SC2086
    xrandr --output "$INTERNAL" --primary --auto --pos 0x0 --rotate normal \
           ${ext:+--output "$ext" --off} $offargs
    rm -f "$TOGGLE"
    setbg && notify-send "🖥️ ${ext:-external monitor} disabled"
fi
