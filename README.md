# Analog Lab

Android öncelikli, çevrimdışı vintage fotoğraf düzenleme uygulaması.

Fotoğraflar yalnızca cihazda işlenir; uygulamada hesap, reklam, analytics veya
sunucuya fotoğraf yükleme bulunmaz.

## Geliştirme

Gereksinimler: Flutter stable, Dart 3.11 veya üzeri ve Android SDK 36.

```powershell
flutter pub get
dart format .
flutter analyze
flutter test
flutter build apk --debug
```

Fiziksel cihaz senaryoları için `DEVICE_TESTS.md`, release imzalama için
`RELEASE_SIGNING.md`, mağaza hazırlığı için `RELEASE_CHECKLIST.md` dosyasına
bakın.
