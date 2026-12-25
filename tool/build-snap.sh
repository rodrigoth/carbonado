#!/usr/bin/env bash
# Builds the snap with the GUI and the CLI in dist/.
# Only committed changes are included.
# Example:
#   ./tool/build-snap.sh

set -euo pipefail

root_dir="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"

mkdir -p "$root_dir/dist"
cd "$root_dir"
snapcraft clean carbonado
snapcraft pack --output dist
