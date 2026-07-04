# Shared helpers, sourced by every script.
set -euo pipefail
ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
# shellcheck source=../config/extent.env
source "$ROOT/config/extent.env"
DATA="$ROOT/data"
mkdir -p "$DATA"
PMTILES="$ROOT/tools/bin/pmtiles"
