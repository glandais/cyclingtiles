# cyclingtiles

Self-hosted [Mapbox Outdoors](https://www.mapbox.com/maps/outdoors)-style map,
built from OpenStreetMap + open elevation data, with one deliberate twist:
**paths, tracks and cycle/hiking routes are visible at much lower zooms than
on standard maps** (z10–11 instead of z13–14).

First iteration targets the **Nantes (France)** area; the build extent is
fully configurable.

![stack](https://img.shields.io/badge/stack-tilemaker%20%C2%B7%20pmtiles%20%C2%B7%20maplibre-blue)

## How it works

| Concern | Tool |
|---|---|
| OSM → vector tiles | [Tilemaker](https://github.com/systemed/tilemaker) (Docker), OpenMapTiles schema, PMTiles output |
| Elevation (DEM) | [Mapterhorn](https://mapterhorn.com) terrarium tiles (1 m IGN RGE ALTI over France), bbox-extracted remotely |
| Contour lines | [maplibre-contour](https://github.com/onthegomap/maplibre-contour), client-side from the DEM |
| Hillshade | MapLibre native `hillshade` layer, same DEM |
| Serving | [go-pmtiles](https://github.com/protomaps/go-pmtiles) + any static file server |
| Style | `style/style.json` — hand-made MapLibre style inspired by Mapbox Outdoors (colors from the BSD-licensed `mapbox-studio-outdoors.tm2`) |

No PostGIS, no database, no build step for the style. A full rebuild for the
Nantes bbox takes ~1 minute.

### Low-zoom outdoor detail

`schema/process-openmaptiles.lua` is a vendored copy of Tilemaker's
OpenMapTiles profile with these changes:

- **Route relations** (`route=bicycle|mtb|hiking|foot`) are scanned; member
  ways get `cycle_route` / `hiking_route` boolean attributes and appear
  **from z10** (styled with colored halos).
- **Cycleways and named paths/tracks** appear from **z11**.
- Everything else keeps the standard OpenMapTiles minzooms (z13/z14), which
  keeps low-zoom tiles small (measured max ≈ 95 KB at z10–12 over Nantes).
- `mountain_peak` starts at z7 (default z11).

## Quick start

Prerequisites: `docker`, `osmium-tool`, `curl`, `python3`, and the `pmtiles`
binary (auto-downloaded to `tools/bin/` — see below).

```sh
# 0. one-time: fetch the go-pmtiles binary
curl -sL https://github.com/protomaps/go-pmtiles/releases/download/v1.30.3/go-pmtiles_1.30.3_Linux_x86_64.tar.gz \
  | tar xz -C tools/bin pmtiles

./scripts/00_download_osm.sh    # Geofabrik extract (~350 MB for Pays de la Loire)
./scripts/01_extract_bbox.sh    # cut the configured bbox (osmium)
./scripts/02_build_vectiles.sh  # tilemaker -> data/osm.pmtiles  (~1 min)
./scripts/03_fetch_terrain.sh   # bbox extract of Mapterhorn DEM (~40 MB)
./scripts/04_fetch_assets.sh    # fonts, sprites, viewer JS libs
./scripts/90_serve.sh           # tiles on :8081, viewer on :8080
```

Then open <http://localhost:8080/viewer/>.

## Changing the region

Edit **`config/extent.env`** — it is the single source of truth:

```sh
REGION_NAME=nantes
GEOFABRIK_URL=https://download.geofabrik.de/europe/france/pays-de-la-loire-latest.osm.pbf
BBOX="-1.95,47.0,-1.2,47.45"    # min_lon,min_lat,max_lon,max_lat
```

Re-run scripts 00–03. Notes for other regions:

- **Coastal extents**: the vendored `schema/config-openmaptiles.json` has the
  `ocean` layer removed (it needs the ~700 MB OSM water polygons shapefile).
  Re-add it and provide `coastline/water_polygons.shp` if your bbox touches
  the sea.
- **High-zoom 1 m DEM**: Mapterhorn's per-subpyramid files carry z13–16.
  Uncomment the second extract in `scripts/03_fetch_terrain.sh` and pick the
  right `6-x-y.pmtiles` from
  [download_urls.json](https://download.mapterhorn.com/download_urls.json).
- The DEM extract works anywhere in the world (Copernicus GLO-30 fallback
  where no national LiDAR is merged).

## Style notes

- Palette follows the classic Mapbox Outdoors look: cream base `#f1efe5`,
  landcover greens (`#d4e2c6` wood → `#eeeed4` farmland), brown contours
  `#8a6f3e`, white roads with grey casings, orange motorways.
- **Cycle routes** get a light-blue halo, **hiking routes** a peach halo
  (from z10). Cycleways are teal-blue dashes, tracks brown dashes, paths
  grey-brown dashes.
- Contour intervals are configured per zoom in `viewer/index.html`
  (`thresholds`) — tuned gentle because the Nantes area is flat.
- The raster-dem source is routed through maplibre-contour's
  `sharedDemProtocolUrl` — do not point it at the raw tile URL; hillshade +
  contours sharing one DEM otherwise triggers maplibre's
  "dem dimension mismatch" error and blank tiles.
- Fonts: Open Sans/Noto glyphs (openmaptiles/fonts). Sprite: osm-liberty.

## Attribution

- Map data © [OpenStreetMap contributors](https://www.openstreetmap.org/copyright) (ODbL)
- Elevation © [Mapterhorn](https://mapterhorn.com/attribution) / IGN RGE ALTI (Licence Ouverte)
- Outdoors palette derived from `mapbox-studio-outdoors.tm2` (BSD-3)
- Sprite from [osm-liberty](https://github.com/maputnik/osm-liberty) (BSD)
