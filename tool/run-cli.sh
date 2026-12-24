#!/usr/bin/env bash
# Runs the Carbonado CLI from source. Arguments are passed to the CLI.
# Examples:
#   ./tool/run-cli.sh
#   ./tool/run-cli.sh --script november.txt

set -euo pipefail

root_dir="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"

cli_args=()
for arg in "$@"; do
  if [[ -f "$arg" ]]; then
    arg="$(realpath -- "$arg")"
  fi
  cli_args+=("$arg")
done

cd "$root_dir/carbonado_cli"
exec dart run bin/carbonado_cli.dart "${cli_args[@]}"
