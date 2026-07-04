#!/usr/bin/env bash
# Serve tiles (go-pmtiles, with CORS) and the static viewer/style assets.
source "$(dirname "$0")/common.sh"

"$PMTILES" serve "$DATA" --port "$TILE_PORT" --cors "*" &
PMTILES_PID=$!
trap 'kill $PMTILES_PID 2>/dev/null' EXIT

echo
echo "Viewer: http://localhost:$WEB_PORT/viewer/"
echo
python3 -m http.server "$WEB_PORT" -d "$ROOT"
