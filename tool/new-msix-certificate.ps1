#Requires -RunAsAdministrator

param(
  [Parameter(Mandatory)]
  [string]$OutputDir
)

$ErrorActionPreference = 'Stop'

$subject = 'CN=Carbonado'
$codeSigningUsage = '2.5.29.37={text}1.3.6.1.5.5.7.3.3'
$noBasicConstraints = '2.5.29.19={text}'
$pfxPath = Join-Path $OutputDir 'carbonado-msix.pfx'
$cerPath = Join-Path $OutputDir 'carbonado-msix.cer'

New-Item -ItemType Directory -Force -Path $OutputDir | Out-Null
$password = Read-Host -AsSecureString 'Certificate password'

$certificate = New-SelfSignedCertificate -Type Custom -Subject $subject -KeyUsage DigitalSignature `
  -FriendlyName 'Carbonado MSIX' -CertStoreLocation 'Cert:\CurrentUser\My' `
  -TextExtension @($codeSigningUsage, $noBasicConstraints)

Export-PfxCertificate -Cert $certificate -FilePath $pfxPath -Password $password | Out-Null
Export-Certificate -Cert $certificate -FilePath $cerPath | Out-Null
Import-Certificate -FilePath $cerPath -CertStoreLocation 'Cert:\LocalMachine\TrustedPeople' | Out-Null

Write-Output "Certificate written to $pfxPath and trusted on this PC."
