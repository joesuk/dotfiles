#!/usr/bin/env bash
set -euo pipefail

NYU_USER="${NYU_USER:-$(cat "$(getent passwd "${SUDO_USER:-$(id -un)}" | cut -d: -f6)/.config/nyu-netid" 2>/dev/null)}"
[ -n "$NYU_USER" ] || { echo "set NYU_USER or put your NetID in ~/.config/nyu-netid" >&2; exit 1; }
VPN_HOST="vpn.nyu.edu"
BROWSER_WRAPPER="/tmp/nyu-browser.sh"

echo "[1/4] Killing existing openconnect processes..."
sudo pkill -f openconnect 2>/dev/null || true

echo "[2/4] Creating browser wrapper at $BROWSER_WRAPPER..."
cat > "$BROWSER_WRAPPER" <<'EOF'
#!/bin/sh
exec sudo -u "$SUDO_USER" xdg-open "$@"
EOF

chmod +x "$BROWSER_WRAPPER"

echo "[3/4] Starting NYU VPN via openconnect..."
echo "A browser window should open for authentication."

sudo openconnect --protocol=anyconnect \
  --user="$NYU_USER" \
  --useragent=AnyConnect \
  --external-browser="$BROWSER_WRAPPER" \
  "$VPN_HOST"

echo "[4/4] VPN process exited."
