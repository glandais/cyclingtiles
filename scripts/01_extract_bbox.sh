#!/usr/bin/env bash
# Cut the configured bbox out of the Geofabrik extract.
# --strategy smart keeps relations (routes, boundaries, multipolygons) that
# straddle the bbox edge complete.
source "$(dirname "$0")/common.sh"

PBF="$DATA/$(basename "$GEOFABRIK_URL")"
OUT="$DATA/$REGION_NAME.osm.pbf"

osmium extract --overwrite --strategy smart --bbox "$BBOX" "$PBF" -o "$OUT"
osmium fileinfo -e "$OUT" | grep -E "Number of|Bounding"
