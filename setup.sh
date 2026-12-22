#!/usr/bin/env bash
# Cat-Conky installer
set -euo pipefail

DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

say()  { printf '\033[1;34m::\033[0m %s\n' "$*"; }
warn() { printf '\033[1;33m!!\033[0m %s\n' "$*"; }

command -v conky >/dev/null || { warn "conky is not installed. Install it first (e.g. apt install conky-all)."; exit 1; }

# ---- network interface -----------------------------------------------------
IFACE="${1:-}"
if [ -z "$IFACE" ]; then
    ROUTE_IF="$(ip route get 1.1.1.1 2>/dev/null | grep -o 'dev [^ ]*' | awk '{print $2}' | head -n1 || true)"
    if [ -n "$ROUTE_IF" ] && [ -e "/sys/class/net/$ROUTE_IF/device" ]; then
        IFACE="$ROUTE_IF"
    else
        # default route may go through a VPN/tun device - prefer a real NIC
        for dev in /sys/class/net/*; do
            name="$(basename "$dev")"
            [ "$name" = lo ] && continue
            [ -e "$dev/device" ] && [ "$(cat "$dev/operstate" 2>/dev/null)" = up ] && { IFACE="$name"; break; }
        done
    fi
fi
if [ -z "$IFACE" ]; then
    IFACE="$(ls /sys/class/net | grep -v '^lo$' | head -n1)"
    warn "Could not detect the default interface, using '$IFACE'. Pass one explicitly: ./setup.sh wlan0"
fi
say "Network interface: $IFACE"

# ---- fonts -----------------------------------------------------------------
mkdir -p "$HOME/.local/share/fonts/monofur"
cp "$DIR"/fonts/monof5*.ttf "$DIR"/fonts/monof_tt.txt "$HOME/.local/share/fonts/monofur/"
fc-cache -f "$HOME/.local/share/fonts" >/dev/null 2>&1 || true

# ---- config and assets -----------------------------------------------------
mkdir -p "$HOME/.lua/scripts" "$HOME/.conky"

if [ -f "$HOME/.conkyrc" ] && ! grep -q "TOP CPU" "$HOME/.conkyrc"; then
    cp "$HOME/.conkyrc" "$HOME/.conkyrc.backup-$(date +%Y%m%d-%H%M%S)"
    say "Backed up the existing ~/.conkyrc"
fi

sed "s/__IFACE__/$IFACE/g" "$DIR/conky.conf" > "$HOME/.conkyrc"
cp "$DIR/lua/haunted.lua" "$HOME/.lua/scripts/haunted.lua"
cp "$DIR/assets/rev-eng.png" "$HOME/.conky/rev-eng.png"
cp "$DIR/click-through.py" "$HOME/.conky/click-through.py"

cat > "$HOME/.conky/start-conky.sh" <<'LAUNCH'
#!/usr/bin/env bash
export LUA_CPATH="${LUA_CPATH:-$HOME/.local/lib/conky/lib?.so;;}"
conky -c "$HOME/.conkyrc" "$@" >/dev/null 2>&1
python3 "$HOME/.conky/click-through.py"
LAUNCH
chmod +x "$HOME/.conky/start-conky.sh"

# ---- lua cairo module check ------------------------------------------------
if [ ! -e "$HOME/.local/lib/conky/libcairo.so" ] && ! ls /usr/lib/x86_64-linux-gnu/lua/5.3/cairo.so >/dev/null 2>&1; then
    warn "Lua 'cairo' module not found - the clock rings will not render."
    warn "If you run conky from its AppImage, extract the bundled libs:"
    warn "  ./conky.AppImage --appimage-extract"
    warn "  mkdir -p ~/.local/lib/conky && cp squashfs-root/usr/lib/conky/*.so ~/.local/lib/conky/"
fi

say "Installed. Start it with: ~/.conky/start-conky.sh"
say "To start it at login, add that command to your desktop's autostart."
