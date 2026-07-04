#!/usr/bin/env bash
# Fetch static assets: font glyphs (Open Sans + Noto fallback), the
# osm-liberty sprite sheet, and pinned viewer JS/CSS libraries.
source "$(dirname "$0")/common.sh"

FONTS_DIR="$ROOT/style/fonts"
if [[ ! -d "$FONTS_DIR/Open Sans Regular" ]]; then
  echo "Downloading font glyphs (noto-open-sans, ~60MB)…"
  TMP=$(mktemp -d)
  curl -L -o "$TMP/fonts.zip" https://github.com/openmaptiles/fonts/releases/download/v2.0/noto-open-sans.zip
  unzip -q "$TMP/fonts.zip" -d "$FONTS_DIR"
  rm -rf "$TMP"
fi
ls "$FONTS_DIR" | head

SPRITE_DIR="$ROOT/style/sprites"
mkdir -p "$SPRITE_DIR"
for f in osm-liberty.json osm-liberty.png osm-liberty@2x.json osm-liberty@2x.png; do
  [[ -f "$SPRITE_DIR/$f" ]] || curl -sL -o "$SPRITE_DIR/$f" "https://maputnik.github.io/osm-liberty/sprites/$f"
done
ls -la "$SPRITE_DIR"

LIB_DIR="$ROOT/viewer/lib"
mkdir -p "$LIB_DIR"
[[ -f "$LIB_DIR/maplibre-gl.js" ]]      || curl -sL -o "$LIB_DIR/maplibre-gl.js"      https://unpkg.com/maplibre-gl@5.24.0/dist/maplibre-gl.js
[[ -f "$LIB_DIR/maplibre-gl.css" ]]     || curl -sL -o "$LIB_DIR/maplibre-gl.css"     https://unpkg.com/maplibre-gl@5.24.0/dist/maplibre-gl.css
[[ -f "$LIB_DIR/maplibre-contour.js" ]] || curl -sL -o "$LIB_DIR/maplibre-contour.js" https://unpkg.com/maplibre-contour@0.1.0/dist/index.min.js
ls -la "$LIB_DIR"
