#!/usr/bin/env bash
# Runs the Carbonado GUI from source on Linux. Arguments are passed to flutter run.
# --seed first adds demo data to the dev database. It cannot be combined with --release.
# Examples:
#   ./tool/run-gui.sh
#   ./tool/run-gui.sh --seed
#   ./tool/run-gui.sh --release

set -euo pipefail

root_dir="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"

seed=false
release=false
flutter_args=()
for arg in "$@"; do
  case "$arg" in
    --seed) seed=true ;;
    --release) release=true; flutter_args+=("$arg") ;;
    *) flutter_args+=("$arg") ;;
  esac
done

if $seed && $release; then
  echo '--seed only works with the dev database. Do not combine it with --release.' >&2
  exit 64
fi

if $seed; then
  data_dir="${XDG_DATA_HOME:-$HOME/.local/share}/carbonado/carbonado-dev"
  (cd "$root_dir/carbonado_cli" && dart run tool/seed_dev_data.dart "$data_dir")
fi

cd "$root_dir/carbonado_gui"
exec flutter run -d linux "${flutter_args[@]}"
