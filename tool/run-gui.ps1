# Runs the Carbonado GUI from source on Windows. Arguments are passed to flutter run.
# --seed first adds demo data to the dev database. It cannot be combined with --release.
# Examples:
#   ./tool/run-gui.ps1
#   ./tool/run-gui.ps1 --seed
#   ./tool/run-gui.ps1 --release

$ErrorActionPreference = 'Stop'

$rootDir = Split-Path -Parent $PSScriptRoot

$seed = $args -contains '--seed'
$release = $args -contains '--release'
$flutterArgs = @($args | Where-Object { $_ -ne '--seed' })

if ($seed -and $release) {
  Write-Error '--seed only works with the dev database. Do not combine it with --release.' -ErrorAction Continue
  exit 64
}

if ($seed) {
  $dataDir = Join-Path $env:APPDATA 'carbonado\carbonado-dev'
  Push-Location (Join-Path $rootDir 'carbonado_cli')
  try {
    dart run tool/seed_dev_data.dart $dataDir
    if ($LASTEXITCODE -ne 0) { exit $LASTEXITCODE }
  } finally {
    Pop-Location
  }
}

Push-Location (Join-Path $rootDir 'carbonado_gui')
try {
  flutter run -d windows @flutterArgs
  exit $LASTEXITCODE
} finally {
  Pop-Location
}
