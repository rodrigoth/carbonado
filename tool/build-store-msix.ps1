# Builds the GUI and the CLI and packs them into one unsigned MSIX for the Microsoft Store in dist\.
# The Store signs it after the upload in Partner Center.
# STORE_IDENTITY_NAME and STORE_PUBLISHER come from the Product identity page of Partner Center.
# Example:
#   $env:STORE_IDENTITY_NAME = '<Package/Identity/Name>'
#   $env:STORE_PUBLISHER = '<Package/Identity/Publisher>'
#   ./tool/build-store-msix.ps1

$ErrorActionPreference = 'Stop'

$rootDir = Split-Path -Parent $PSScriptRoot
$guiDir = Join-Path $rootDir 'carbonado_gui'
$cliDir = Join-Path $rootDir 'carbonado_cli'
$releaseDir = Join-Path $guiDir 'build\windows\x64\runner\Release'
$cliBundleDir = Join-Path $cliDir 'build\cli\bundle'
$packagedCliDir = Join-Path $releaseDir 'cli'
$distDir = Join-Path $rootDir 'dist'
$cliExecutable = 'cli\bin\carbonado_cli.exe'
$cliAlias = 'carbonado-cli.exe'
$storeDisplayName = 'Carbonado Budget'
$storeIdentityName = $env:STORE_IDENTITY_NAME
$storePublisher = $env:STORE_PUBLISHER
$storePublisherDisplayName = 'Carbonado Budget'
$storeLanguages = 'en-us,fr-fr,pt-br'

if (-not $storeIdentityName -or -not $storePublisher) {
  throw 'Set STORE_IDENTITY_NAME and STORE_PUBLISHER.'
}

$namespaces = @{
  m        = 'http://schemas.microsoft.com/appx/manifest/foundation/windows10'
  uap      = 'http://schemas.microsoft.com/appx/manifest/uap/windows10'
  uap3     = 'http://schemas.microsoft.com/appx/manifest/uap/windows10/3'
  desktop  = 'http://schemas.microsoft.com/appx/manifest/desktop/windows10'
}

function Invoke-In([string]$dir, [scriptblock]$command) {
  Push-Location $dir
  try {
    & $command
    if ($LASTEXITCODE -ne 0) { exit $LASTEXITCODE }
  } finally {
    Pop-Location
  }
}

function Set-StoreManifest([string]$manifestPath) {
  $manifest = [xml](Get-Content -LiteralPath $manifestPath -Raw)
  $manager = New-Object Xml.XmlNamespaceManager $manifest.NameTable
  $namespaces.GetEnumerator() | ForEach-Object { $manager.AddNamespace($_.Key, $_.Value) }

  $app = $manifest.SelectSingleNode('/m:Package/m:Applications/m:Application', $manager)
  $lockScreen = $app.SelectSingleNode('uap:VisualElements/uap:LockScreen', $manager)
  $lockScreen.ParentNode.RemoveChild($lockScreen) | Out-Null

  $extensions = $manifest.CreateElement('Extensions', $namespaces.m)
  $extension = $manifest.CreateElement('uap3', 'Extension', $namespaces.uap3)
  $extension.SetAttribute('Category', 'windows.appExecutionAlias')
  $extension.SetAttribute('Executable', $cliExecutable)
  $extension.SetAttribute('EntryPoint', 'Windows.FullTrustApplication')
  $aliases = $manifest.CreateElement('uap3', 'AppExecutionAlias', $namespaces.uap3)
  $alias = $manifest.CreateElement('desktop', 'ExecutionAlias', $namespaces.desktop)
  $alias.SetAttribute('Alias', $cliAlias)
  $aliases.AppendChild($alias) | Out-Null
  $extension.AppendChild($aliases) | Out-Null
  $extensions.AppendChild($extension) | Out-Null
  $app.AppendChild($extensions) | Out-Null

  $manifest.Save($manifestPath)
}

$appVersionFile = Join-Path $rootDir 'packages\carbonado_platform\lib\config\app_version.dart'
$version = [regex]::Match((Get-Content -LiteralPath $appVersionFile -Raw), "current = '([0-9.]+)'").Groups[1].Value
$msixName = "carbonado-$version-store"
$msixArgs = @(
  '--version', "$version.0",
  '--store',
  '--display-name', $storeDisplayName,
  '--identity-name', $storeIdentityName,
  '--publisher', $storePublisher,
  '--publisher-display-name', $storePublisherDisplayName,
  '--languages', $storeLanguages
)

Invoke-In $guiDir { flutter build windows --release }
Invoke-In $cliDir { dart build cli -o build/cli }

Remove-Item -LiteralPath $packagedCliDir -Recurse -Force -ErrorAction SilentlyContinue
Copy-Item -LiteralPath $cliBundleDir -Destination $packagedCliDir -Recurse

Invoke-In $guiDir { dart run msix:build @msixArgs }
New-Item -ItemType Directory -Path $distDir -Force | Out-Null
Set-StoreManifest (Join-Path $releaseDir 'AppxManifest.xml')
Invoke-In $guiDir { dart run msix:pack @msixArgs -o $distDir -n $msixName }

Write-Output "MSIX written to $(Join-Path $distDir "$msixName.msix")"
