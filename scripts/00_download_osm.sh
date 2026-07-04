#!/usr/bin/env bash
# Download the Geofabrik extract covering the configured bbox (skips if present).
source "$(dirname "$0")/common.sh"

PBF="$DATA/$(basename "$GEOFABRIK_URL")"
if [[ -f "$PBF" ]]; then
  echo "Already present: $PBF"
else
  curl -L -o "$PBF" "$GEOFABRIK_URL"
fi
