param(
  [string]$ApkPath = "build/app/outputs/flutter-apk/app-debug.apk",
  [string]$AndroidSdk = ""
)
$ErrorActionPreference = "Stop"
$apk = [System.IO.Path]::GetFullPath($ApkPath)
if (-not (Test-Path -LiteralPath $apk)) { throw "APK bulunamadı: $apk" }

if ([string]::IsNullOrWhiteSpace($AndroidSdk)) {
  $localProperties = Get-Content -LiteralPath "android/local.properties"
  $sdkLine = $localProperties | Where-Object { $_ -like "sdk.dir=*" } | Select-Object -First 1
  if ($null -eq $sdkLine) { throw "Android SDK yolu bulunamadı." }
  $AndroidSdk = $sdkLine.Substring(8).Replace("\\", "\")
}

$zipalign = Get-ChildItem -LiteralPath (Join-Path $AndroidSdk "build-tools") -Directory |
  Sort-Object Name -Descending |
  ForEach-Object { Join-Path $_.FullName "zipalign.exe" } |
  Where-Object { Test-Path -LiteralPath $_ } |
  Select-Object -First 1
if ($null -eq $zipalign) { throw "zipalign bulunamadı." }

& $zipalign -c -P 16 -v 4 $apk
if ($LASTEXITCODE -ne 0) {
  throw "APK 16 KB page-size zip alignment kontrolünden geçemedi."
}
Write-Host "PASS: APK 16 KB page-size zip alignment kontrolünden geçti."
