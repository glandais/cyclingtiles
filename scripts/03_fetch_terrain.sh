#!/usr/bin/env bash
# Extract the configured bbox from Mapterhorn's global terrain PMTiles
# (terrarium-encoded DEM, 512px tiles) via remote HTTP range requests.
# planet.pmtiles covers z0-12; per-z6-subpyramid files carry z13-16 (1m IGN
# over France) — enable the second extract if you want high-zoom relief.
source "$(dirname "$0")/common.sh"

"$PMTILES" extract https://download.mapterhorn.com/planet.pmtiles \
  "$DATA/terrain.pmtiles" --bbox="$BBOX"

# Optional 1m high-zoom DEM (z13-16). Find the right subpyramid file(s) for
# your bbox in https://download.mapterhorn.com/download_urls.json
# "$PMTILES" extract https://download.mapterhorn.com/6-31-22.pmtiles \
#   "$DATA/terrain_hires.pmtiles" --bbox="$BBOX" --maxzoom=14

"$PMTILES" show "$DATA/terrain.pmtiles"
