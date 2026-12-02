#!/usr/bin/env bash
set -euo pipefail

PROJECT_DIR="$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)"
LOCAL_BIN="$HOME/.local/bin"
APPS_DIR="$HOME/.local/share/applications"
DESKTOP_DIR="$(xdg-user-dir DESKTOP 2>/dev/null || echo "$HOME/Desktop")"
LAUNCHER="$LOCAL_BIN/launch-cualsol.sh"
ICON_PATH="$PROJECT_DIR/assets/icono.ico"

mkdir -p "$LOCAL_BIN" "$APPS_DIR"

cat >"$LAUNCHER" <<EOF
#!/usr/bin/env bash
set -euo pipefail

PROJECT_DIR="$PROJECT_DIR"
BIN="\$PROJECT_DIR/target/release/cualsol"
LOG="/tmp/cualsol-build.log"

cd "\$PROJECT_DIR"

if ! cargo build --release -p cualsol >"\$LOG" 2>&1; then
    command -v notify-send >/dev/null 2>&1 && \\
        notify-send -u critical "Cual Solitaire" "Error al compilar. Ver \$LOG"
    exit 1
fi

exec "\$BIN" "\$@"
EOF
chmod +x "$LAUNCHER"

DESKTOP_CONTENT="[Desktop Entry]
Type=Application
Name=Cual Solitaire
Comment=Solitario de escritorio (compila si hay cambios)
Path=$PROJECT_DIR
Exec=$LAUNCHER
Icon=$ICON_PATH
StartupWMClass=Cual Solitaire
Terminal=false
Categories=Game;CardGame;
"

printf '%s' "$DESKTOP_CONTENT" >"$APPS_DIR/cualsol.desktop"
update-desktop-database "$APPS_DIR" 2>/dev/null || true

if [ -d "$DESKTOP_DIR" ]; then
    printf '%s' "$DESKTOP_CONTENT" >"$DESKTOP_DIR/CualSolitaire.desktop"
    chmod +x "$DESKTOP_DIR/CualSolitaire.desktop"
fi

echo "Listo. Acceso directo e ícono registrados para $PROJECT_DIR"
