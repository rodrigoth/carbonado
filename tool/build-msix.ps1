# Builds the GUI and the CLI and packs them into one signed MSIX in dist\.
# The CLI runs as carbonado-cli.
# The certificate password comes from MSIX_CERT_PASSWORD, or a prompt.
# Example:
#   ./tool/build-msix.ps1 $HOME\carbonado-certificate\carbonado-msix.pfx

param(
  [Parameter(Mandatory)]
  [string]$CertificatePath
)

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
$cliAppId = 'carbonadocli'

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

function Add-CliApplication([string]$manifestPath) {
  $manifest = [xml](Get-Content -LiteralPath $manifestPath -Raw)
  $manager = New-Object Xml.XmlNamespaceManager $manifest.NameTable
  $namespaces.GetEnumerator() | ForEach-Object { $manager.AddNamespace($_.Key, $_.Value) }

  $guiApp = $manifest.SelectSingleNode('/m:Package/m:Applications/m:Application', $manager)
  $cliApp = $guiApp.CloneNode($true)
  $cliApp.SetAttribute('Id', $cliAppId)
  $cliApp.SetAttribute('Executable', $cliExecutable)
  $cliApp.SelectSingleNode('uap:VisualElements', $manager).SetAttribute('AppListEntry', 'none')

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
  $cliApp.AppendChild($extensions) | Out-Null

  $guiApp.ParentNode.AppendChild($cliApp) | Out-Null
  $manifest.Save($manifestPath)
}

$CertificatePath = (Resolve-Path -LiteralPath $CertificatePath).Path
$password = $env:MSIX_CERT_PASSWORD
if (-not $password) {
  $password = [Net.NetworkCredential]::new('', (Read-Host -AsSecureString 'Certificate password')).Password
}

$appVersionFile = Join-Path $rootDir 'packages\carbonado_platform\lib\config\app_version.dart'
$version = [regex]::Match((Get-Content -LiteralPath $appVersionFile -Raw), "current = '([0-9.]+)'").Groups[1].Value
$msixArgs = @('--version', "$version.0", '-c', $CertificatePath, '-p', $password)

Invoke-In $guiDir { flutter build windows --release }
Invoke-In $cliDir { dart build cli -o build/cli }

Remove-Item -LiteralPath $packagedCliDir -Recurse -Force -ErrorAction SilentlyContinue
Copy-Item -LiteralPath $cliBundleDir -Destination $packagedCliDir -Recurse

Invoke-In $guiDir { dart run msix:build @msixArgs }
Add-CliApplication (Join-Path $releaseDir 'AppxManifest.xml')
Invoke-In $guiDir { dart run msix:pack @msixArgs -o $distDir -n "carbonado-$version" }

Write-Output "MSIX written to $(Join-Path $distDir "carbonado-$version.msix")"
