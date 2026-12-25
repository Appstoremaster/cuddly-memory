#!/usr/bin/env bash
# Lädt Godot 4.8-stable (Linux x86_64) nach .tools/ und macht es ausführbar.
# Export-Templates optional mit --templates (ca. 1,35 GB, Ziel: ~/.local/share/godot/export_templates/4.8.stable).
set -euo pipefail

VERSION="4.8-stable"
ZIEL="$(cd "$(dirname "$0")/.." && pwd)/.tools"
mkdir -p "$ZIEL"

if [ ! -x "$ZIEL/godot" ]; then
  echo "Lade Godot $VERSION ..."
  curl -fL -o "$ZIEL/godot.zip" \
    "https://github.com/godotengine/godot/releases/download/${VERSION}/Godot_v${VERSION}_linux.x86_64.zip"
  unzip -o -q "$ZIEL/godot.zip" -d "$ZIEL"
  rm -f "$ZIEL/godot.zip"
  mv "$ZIEL/Godot_v${VERSION}_linux.x86_64" "$ZIEL/godot"
  chmod +x "$ZIEL/godot"
fi

"$ZIEL/godot" --version

if [ "${1:-}" = "--templates" ]; then
  TPL_DIR="${HOME}/.local/share/godot/export_templates/${VERSION}"
  mkdir -p "$TPL_DIR"
  echo "Lade Export-Templates $VERSION ..."
  curl -fL -o "$ZIEL/templates.tpz" \
    "https://github.com/godotengine/godot/releases/download/${VERSION}/Godot_v${VERSION}_export_templates.tpz"
  unzip -o -q "$ZIEL/templates.tpz" -d "$ZIEL/templates_tmp"
  cp -r "$ZIEL/templates_tmp/templates/." "$TPL_DIR/"
  rm -rf "$ZIEL/templates_tmp" "$ZIEL/templates.tpz"
  echo "Templates installiert in $TPL_DIR"
fi
