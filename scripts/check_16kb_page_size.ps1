param([string]$ApkPath = "build/app/outputs/flutter-apk/app-debug.apk")
if (-not (Test-Path -LiteralPath $ApkPath)) { throw "APK bulunamadı: $ApkPath" }
$sevenZip = Get-Command 7z -ErrorAction SilentlyContinue
if ($null -eq $sevenZip) {
  Write-Host "7z bulunamadı. Android Studio APK Analyzer ile lib/**/*.so LOAD segment alignment değerlerini 0x4000 olarak doğrulayın."
  exit 2
}
7z l $ApkPath | Select-String "\.so$"
Write-Host "Listelenen native kitaplıkları llvm-readelf -l ile 0x4000 alignment açısından denetleyin."
