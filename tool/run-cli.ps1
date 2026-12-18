# Runs the Carbonado CLI from source. Arguments are passed to the CLI.
# Examples:
#   ./tool/run-cli.ps1
#   ./tool/run-cli.ps1 --script november.txt

$ErrorActionPreference = 'Stop'

$cliDir = Join-Path (Split-Path -Parent $PSScriptRoot) 'carbonado_cli'

$cliArgs = @($args | ForEach-Object {
  if (Test-Path -LiteralPath $_ -PathType Leaf) { (Resolve-Path -LiteralPath $_).Path } else { $_ }
})

Push-Location $cliDir
try {
  dart run bin/carbonado_cli.dart @cliArgs
  exit $LASTEXITCODE
} finally {
  Pop-Location
}
