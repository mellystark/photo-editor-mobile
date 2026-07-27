# Analog Lab v1.0.0 İlerleme Kaydı

## Mevcut mimari

- Flutter 3 stable revision `ff37bef603469fb030f2b72995ab929ccfc227f0`,
  Dart 3.11.1; Android öncelikli tek uygulama modülü.
- GoRouter ile ana sayfa, taslaklar ve editör akışı.
- Riverpod `NotifierProvider.family` ile `EditorSession` başına editör durumu ve
  700 ms gecikmeli taslak autosave.
- `EditRecipe` JSON tabanlı, eski crop/rotation verisini okuyabilen merkezi
  düzenleme tarifi; `ImportedPhoto` original/preview/thumbnail yollarını taşır.
- Drift şema sürümü 1; `Projects` tablosu proje meta verisini ve recipe JSON'u
  saklar. `ProjectRepository` import, açma, autosave ve silmeyi yönetir.
- Önizleme Flutter widget/CustomPainter katmanlarıyla procedural renk, gren,
  vinyet, ışık sızıntısı, tarih, çerçeve ve gerçek normalize crop gösterir.
- Import `image_picker` ve `image` paketiyle uygulama içi original/preview/
  thumbnail dosyaları üretir.
- Henüz gerçek yüksek çözünürlüklü export, galeri kaydı/paylaşım, export sonuç
  ekranı, undo/redo, tam taslak yönetimi, ayarlar/onboarding yok.

## Başlangıç doğrulaması

- `dart --version`: başarılı — Dart SDK 3.11.1 stable.
- Flutter revision: `ff37bef603469fb030f2b72995ab929ccfc227f0` (stable);
  `flutter --version` sandbox içinde kullanıcı Pub/analytics dizini erişimi
  nedeniyle zaman aşımına uğradı. Yetkili Flutter komutları çalışıyor.
- `flutter pub get`: başarılı.
- `dart format .`: başarılı.
- `flutter analyze`: başarılı, sorun yok.
- `flutter test`: başarılı, 29 test geçti.

## Tamamlanan işler

- Repository ağacı, pubspec, temel domain modelleri, Drift tablosu/repository,
  editor controller/preview yapısı, Android manifest/Gradle ve mevcut test
  dosyaları incelendi.
- Paket/application kimliğinin zaten
  `com.melikecakmakoglu.analog_lab`, sürümün `1.0.0+1` olduğu doğrulandı.
- Ana manifestte geniş medya okuma izni bulunmadığı doğrulandı.
- `originalPath` okuyan ve `compute` isolate'ında EXIF orientation, rotation,
  normalize crop, renk, ışık, güneş, vinyet, gren, deterministic toz/çizik,
  çerçeve ve en son tarih uygulayan export renderer eklendi.
- Standart (2048/88), yüksek (4096/92) ve orijinal (95) kalite profilleri ile
  JPEG/PNG format modeli, export durum/aşama modeli ve dosya adlandırma eklendi.
- Android MediaStore galeri kaydı, FileProvider paylaşımı ve galeride açma
  platform kanalı eklendi. Geniş okuma izni yok; yalnız Android 28 ve altı için
  `WRITE_EXTERNAL_STORAGE maxSdkVersion=28` kullanılıyor.
- Export seçim, ilerleme/hata ve ayrı başarı ekranı eklendi.
- 50 adımlı undo/redo, redo temizleme, autosave ile history restore, önce/sonra
  basılı tutma ve geri alınabilir “Tümünü Sıfırla” eklendi.
- compileSdk/targetSdk 36, güvenli opsiyonel release signing yapısı ve release/
  privacy/manual configuration belgeleri eklendi.
- Debug APK üretildi:
  `build/app/outputs/flutter-apk/app-debug.apk`.

## Devam eden işler

- Fiziksel cihazda MediaStore, paylaşım ve 48/108 MP bellek testi.
- Preview ile CPU export renk/gradient matematiğinin piksel seviyesinde
  eşitlenmesi; mevcut iki renderer görsel olarak yaklaşık ama birebir değildir.
- Toz/çizik/güneş için tam seçim UI'sı, slider history gesture gruplaması.
- Taslak yeniden adlandırma/kopyalama/paylaşım/cleanup ve Drift migration.
- Onboarding, ayarlar, uygulama içi gizlilik/lisans ekranları.
- İstenen widget, integration ve golden test matrisinin kalan bölümü.

## Engeller

- Fiziksel Android cihaz bağlı değil; platform kanalı çalışma zamanı doğrulaması
  yapılamadı.
- Gerçek upload keystore/key.properties bilinçli olarak yok; release AAB
  imzalanamaz.
- 108 MP orijinal profili `image` paketinin tam bitmap decode davranışı
  nedeniyle düşük bellekli cihazlarda hâlâ OOM riski taşır; native tiled decode
  tamamlanmadı.

## Son doğrulama

- `flutter pub get`: başarılı.
- `dart format .`: başarılı.
- `flutter analyze`: başarılı, “No issues found”.
- `flutter test`: başarılı, 29/29.
- `flutter build apk --debug`: başarılı (490,9 sn).
