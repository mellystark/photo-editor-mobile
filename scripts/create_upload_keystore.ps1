param(
  [Parameter(Mandatory = $true)][string]$OutputPath,
  [Parameter(Mandatory = $true)][string]$Alias
)
$resolvedParent = [System.IO.Path]::GetFullPath((Split-Path $OutputPath -Parent))
New-Item -ItemType Directory -Force -Path $resolvedParent | Out-Null
keytool -genkeypair -v -keystore $OutputPath -alias $Alias -keyalg RSA -keysize 4096 -validity 10000
Write-Host "Keystore oluşturuldu. Parolaları repository dışında güvenle saklayın."
