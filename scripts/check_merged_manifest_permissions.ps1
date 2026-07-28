param(
  [string]$ManifestPath =
    "build/app/intermediates/merged_manifests/debug/processDebugManifest/AndroidManifest.xml"
)
$ErrorActionPreference = "Stop"
$manifest = [System.IO.Path]::GetFullPath($ManifestPath)
if (-not (Test-Path -LiteralPath $manifest)) {
  throw "Merged manifest bulunamadı: $manifest"
}
$content = Get-Content -LiteralPath $manifest -Raw
$forbidden = @(
  "android.permission.READ_MEDIA_IMAGES",
  "android.permission.READ_EXTERNAL_STORAGE",
  "android.permission.MANAGE_EXTERNAL_STORAGE"
)
foreach ($permission in $forbidden) {
  if ($content.Contains($permission)) {
    throw "Yasak geniş medya izni bulundu: $permission"
  }
}
if (
  $content.Contains("android.permission.WRITE_EXTERNAL_STORAGE") -and
  -not $content.Contains('android:maxSdkVersion="28"')
) {
  throw "WRITE_EXTERNAL_STORAGE maxSdkVersion=28 ile sınırlı değil."
}
Write-Host "PASS: Geniş medya okuma/yönetim izni yok; legacy yazma izni sınırlı."
