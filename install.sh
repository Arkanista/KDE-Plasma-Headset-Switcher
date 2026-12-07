#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PKG_DIR="$SCRIPT_DIR/package"
APPLET_ID="com.arkanis.headsetswitcher"

if ! command -v kpackagetool6 >/dev/null 2>&1; then
    echo "Error: kpackagetool6 not found (required for KDE Plasma 6)." >&2
    exit 1
fi

if [[ "${1:-}" == "--uninstall" ]]; then
    if kpackagetool6 -t Plasma/Applet --list | grep -qx "$APPLET_ID"; then
        kpackagetool6 -t Plasma/Applet -r "$APPLET_ID"
        echo "Uninstalled widget: $APPLET_ID"
    else
        echo "Widget $APPLET_ID is not installed."
    fi
    exit 0
fi

if kpackagetool6 -t Plasma/Applet --list | grep -qx "$APPLET_ID"; then
    kpackagetool6 -t Plasma/Applet -u "$PKG_DIR"
    echo "Updated widget: $APPLET_ID"
else
    kpackagetool6 -t Plasma/Applet -i "$PKG_DIR"
    echo "Installed widget: $APPLET_ID"
fi
