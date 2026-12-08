#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PKG_DIR="$ROOT_DIR/package"
META_FILE="$PKG_DIR/metadata.json"

if ! command -v zip >/dev/null 2>&1; then
    echo "Error: zip is required to build a .plasmoid archive." >&2
    exit 1
fi

if ! command -v python3 >/dev/null 2>&1; then
    echo "Error: python3 is required to read package/metadata.json." >&2
    exit 1
fi

read -r APPLET_ID VERSION < <(python3 -c '
import json, sys
with open(sys.argv[1], "r", encoding="utf-8") as f:
    meta = json.load(f)
kplugin = meta["KPlugin"]
print(kplugin["Id"], kplugin["Version"])
' "$META_FILE")

OUT_FILE="$ROOT_DIR/${APPLET_ID}-${VERSION}.plasmoid"
rm -f "$OUT_FILE"

(
    cd "$PKG_DIR"
    zip -rq "$OUT_FILE" metadata.json contents/ -x "*~" "*.swp" "*.swo" ".DS_Store"
)

echo "Built package: $OUT_FILE"
if command -v unzip >/dev/null 2>&1; then
    unzip -l "$OUT_FILE"
fi
