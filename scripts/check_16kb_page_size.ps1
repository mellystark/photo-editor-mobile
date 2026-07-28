param(
  [string]$ApkPath = "build/app/outputs/flutter-apk/app-debug.apk",
  [string]$AndroidSdk = "",
  [string]$AndroidNdk = ""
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

if ([string]::IsNullOrWhiteSpace($AndroidNdk)) {
  $AndroidNdk = Get-ChildItem -LiteralPath (Join-Path $AndroidSdk "ndk") -Directory |
    Sort-Object Name -Descending |
    Select-Object -First 1 -ExpandProperty FullName
}
$readelf = Join-Path $AndroidNdk "toolchains/llvm/prebuilt/windows-x86_64/bin/llvm-readelf.exe"
if (-not (Test-Path -LiteralPath $readelf)) {
  throw "llvm-readelf bulunamadı: $readelf"
}

Add-Type -AssemblyName System.IO.Compression.FileSystem
$temporaryRoot = Join-Path ([System.IO.Path]::GetTempPath()) (
  "analog_lab_16kb_" + [Guid]::NewGuid().ToString("N")
)
[System.IO.Directory]::CreateDirectory($temporaryRoot) | Out-Null
$archive = $null
try {
  $archive = [System.IO.Compression.ZipFile]::OpenRead($apk)
  $nativeEntries = @(
    $archive.Entries | Where-Object {
      $_.FullName -match '^lib/(arm64-v8a|x86_64)/.+\.so$'
    }
  )
  if ($nativeEntries.Count -eq 0) {
    throw "APK içinde denetlenecek 64-bit native kütüphane bulunamadı."
  }
  foreach ($entry in $nativeEntries) {
    $safeName = $entry.FullName.Replace("/", "_")
    $extracted = Join-Path $temporaryRoot $safeName
    [System.IO.Compression.ZipFileExtensions]::ExtractToFile(
      $entry,
      $extracted,
      $true
    )
    $loadLines = @(& $readelf -lW $extracted | Where-Object {
      $_ -match '^\s*LOAD\s+'
    })
    if ($LASTEXITCODE -ne 0 -or $loadLines.Count -eq 0) {
      throw "ELF program header okunamadı: $($entry.FullName)"
    }
    foreach ($line in $loadLines) {
      if ($line -notmatch '(0x[0-9a-fA-F]+)\s*$') {
        throw "ELF LOAD alignment değeri okunamadı: $($entry.FullName)"
      }
      $alignment = [Convert]::ToInt64($Matches[1].Substring(2), 16)
      if ($alignment -lt 0x4000) {
        throw "16 KB ELF LOAD alignment başarısız: $($entry.FullName) $($Matches[1])"
      }
    }
    Write-Host "PASS ELF: $($entry.FullName)"
  }
} finally {
  if ($null -ne $archive) { $archive.Dispose() }
  $resolvedTemporary = [System.IO.Path]::GetFullPath($temporaryRoot)
  $resolvedSystemTemp = [System.IO.Path]::GetFullPath(
    [System.IO.Path]::GetTempPath()
  )
  if ($resolvedTemporary.StartsWith($resolvedSystemTemp)) {
    Remove-Item -LiteralPath $resolvedTemporary -Recurse -Force -ErrorAction SilentlyContinue
  }
}
Write-Host "PASS: Tüm 64-bit ELF LOAD segmentleri en az 16 KB hizalı."
