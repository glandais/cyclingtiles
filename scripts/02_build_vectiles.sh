#!/usr/bin/env bash
# Build OpenMapTiles-schema vector tiles (PMTiles) with tilemaker.
# Uses the vendored schema in schema/ (patched for low-zoom paths/tracks).
source "$(dirname "$0")/common.sh"

IMG=ghcr.io/systemed/tilemaker:master

docker run --rm \
  -v "$DATA":/data \
  -v "$ROOT/schema":/schema \
  "$IMG" \
  /data/"$REGION_NAME".osm.pbf \
  --output /data/osm.pmtiles \
  --config /schema/config-openmaptiles.json \
  --process /schema/process-openmaptiles.lua

"$PMTILES" show "$DATA/osm.pmtiles"
