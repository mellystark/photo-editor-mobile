# Analog Lab v1.0.0 İlerleme Kaydı

> Bu dosyadaki tarihli bölümler geliştirme sırasında alınmış kanıt
> anlık görüntüleridir. En alttaki tarihli doğrulama güncel durumu temsil eder.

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

## V1 completion dalı — 28 Temmuz

- Dal: `release/v1-completion`
- Ortak `EffectRenderSpec`, `RenderLayer`, normalize crop/konum ve ortak
  deterministic seed fonksiyonları eklendi.
- Katman sırası `source → rotation → crop → color → sun → light leak →
  vignette → grain → dust → scratch → frame → date` olarak tanımlandı.
- History transaction başlatma/commit/iptal API'si eklendi; 100 ara güncelleme
  için tek history kaydı testi eklendi.
- Kamera CTA gerçek `ImageSource.camera` import hattına bağlandı; lost-data
  recovery aynı servis üzerinden korunuyor.
- Drift schemaVersion 2: proje son export alanları ve özel preset tablosu;
  v1→v2 add-column/create-table migration.
- Üç sayfalı onboarding, kalıcı export/haptic/metadata ayarları, uygulama içi
  gizlilik ve lisans sayfası eklendi.
- Store listing, Data Safety, content rating, tester rehberi, privacy/support
  HTML ve release yardımcı scriptleri eklendi.
- Son ara doğrulama: `flutter analyze` temiz, `flutter test` 32/32 başarılı.

### Açık release işleri

- Preview/export pixel-diff fixture ve tek renk matrisi uygulaması.
- Android tile tabanlı 48/108 MP original renderer, iptal/depolama bütçesi.
- Slider ve pan callback'lerinin transaction API'sine eksiksiz bağlanması.
- Dust/scratch/sun-ray altışar stil tam editör UI'sı.
- Preset repository/favoriler ve taslak rename/duplicate/export/share/cleanup.
- Widget/golden/integration test matrisinin kalan bölümü.
- Native icon/splash, merged manifest ve 16 KB ELF alignment kesin doğrulaması.

## Doğrulanmış güncel durum — 28 Temmuz 2026

- Drift `schemaVersion = 2`; v1 projeleri için son export sütunları güvenli
  `addColumn` migration'ıyla, `Presets` tablosu `createTable` ile ekleniyor.
- Preview/export ortak `EffectRenderSpec`, sabit `RenderLayer` sırası, normalize
  konum/crop, renk matematiği ve project/effect/variation seed hesabını kullanıyor.
- Tarih katmanı çerçeveden sonra çiziliyor. Gerçek Flutter repaint-boundary
  preview raster'ı ile CPU export renk matematiği aynı fixture üzerinde
  karşılaştırılıyor: maksimum kanal farkı `2/255`, ortalama fark `0,536/255`.
  Tolerans, beş ardışık GPU renk filtresindeki 8-bit ara yuvarlama için açıkça
  testte belgelenmiştir.
- Bütün slider ve konum gesture'ları begin/commit/cancel transaction kullanıyor;
  100 ara slider değeri tek undo adımı testi geçiyor.
- Dust, scratch ve sun-ray için altışar prosedürel stil, kalıcı varyasyon, ortak
  seed, yoğunluk/ölçek/dönüş/X/Y kontrolleri ve preview/export uygulaması mevcut.
- Kamera importu ve `retrieveLostData`, preset oluşturma/favori/rename/delete/
  reorder/editörde uygulama, taslak rename/duplicate/export/son çıktıyı paylaşma/
  güvenli orphan cleanup tamamlandı.
- Export varsayılan kalite/formatı ayarlardan okunuyor. Temp dosya, atomik taşıma,
  boş alan kontrolü, iptal ve kullanıcı dostu hata eşlemesi mevcut.
- Android adaptive icon/splash özgün vektör varlıklarla hazırlandı. Release
  shrink/minify ve imzalı-key.properties varsa release signing yapılandırıldı.
- Merged manifest kontrolünde `READ_MEDIA_IMAGES`, `READ_EXTERNAL_STORAGE` ve
  `MANAGE_EXTERNAL_STORAGE` bulunmadı. Yalnız Android 28 ve altı için
  `WRITE_EXTERNAL_STORAGE maxSdkVersion=28` var.
- `zipalign -c -P 16 -v 4` ile debug APK 16 KB zip alignment kontrolü geçti.
- Son doğrulama: `flutter analyze` temiz; `flutter test` 44/44 başarılı;
  `flutter build apk --debug` başarılı.
- Debug APK:
  `build/app/outputs/flutter-apk/app-debug.apk` — 219.669.838 bayt.

### Kapanmadan önce kalan doğrulanabilir işler

- Orijinal kalite için gerçekten tile/region decode yapan ve tam kaynak bitmap'i
  RAM'e almayan Android renderer henüz yok. Mevcut isolate renderer orijinali tam
  decode ettiği için 48/108 MP düşük bellek cihazlarında OOM riski sürüyor.
- Standart/yüksek profilde decode aşamasında downsample yerine decode sonrasında
  resize yapılıyor.
- Crop/rotation/overlay/frame/date katmanlarını birlikte kapsayan uçtan uca
  pixel-diff/golden kanıtı ve istenen geniş widget/golden/integration matrisi eksik.
- Android cihaz bağlı olmadığından kamera, MediaStore, paylaşım, process-death ve
  48/108 MP akışları çalışma zamanında doğrulanmadı.
- Upload keystore bulunmadığından release AAB bilinçli olarak üretilmedi.

## Sonraki doğrulama — 28 Temmuz 2026 03:20

- Standart/Yüksek Android export, EXIF yönü + quarter-turn + crop işlemlerini
  background executor'da yapıyor ve `BitmapFactory.inSampleSize` değerini decode
  öncesinde hedef uzun kenara göre seçiyor. Böylece 48/108 MP kaynak bu iki
  profilde Dart isolate'ına tam çözünürlükte açılmıyor.
- Native hazırlama `requestId` ile iptal ediliyor; OOM/decode/cancel hata kodları
  ayrı Türkçe mesajlara çevriliyor.
- JPEG export ayarları artık gerçek: çekim tarihi tercihe göre kopyalanıyor,
  konum varsayılan olarak temizleniyor, kullanıcı konumu korumayı seçerse GPS
  koordinatı aktarılıyor.
- Sun ray, dust ve scratch fotoğraf üzerinde dokunma/sürükleme ile taşınabiliyor;
  modlar geri tuşuyla kapanıyor ve dış pointer transaction'ı tek undo oluşturuyor.
- Ana sayfa gerçek özel preset sayısı ile Drift tabanlı son üç taslağı gösteriyor;
  empty/loading/error/retry durumları widget testinde doğrulandı.
- In-memory Drift testleri built-in koruması, özel preset sanitizasyonu, favori/
  rename/reorder, güvenli orphan cleanup ve gerçek sqlite v1→v2 migration
  sırasında recipe korunmasını doğruluyor.
- Fiziksel cihaz için fixture import→preset→renk→light→sun→dust→scratch→date→
  frame→crop→undo/redo→JPEG export→reopen→duplicate→rename→delete entegrasyon
  testi eklendi. Bu ortamda Android cihaz yok; `flutter devices` yalnız Windows,
  Chrome ve Edge gösterdi.
- Son doğrulama: `flutter analyze` temiz; `flutter test` 56/56 başarılı;
  `flutter build apk --debug` başarılı.

## Görsel ve widget test genişletmesi — 28 Temmuz 2026 03:50

- Dokuz deterministic golden baseline eklendi: home, küçük ekran, editor original,
  preset, light+sun, dust+scratch, frame+date, crop overlay ve export success.
  Baselinelar `--update-goldens` olmadan tekrar karşılaştırıldı ve geçti.
- Golden PNG'ler görsel olarak incelendi. Frame+date çıktısında tarih katmanı
  çerçevenin üstünde; light/sun çıktısında procedural katmanlar aktif; 320×568
  home küçük ekran çıktısında taşma yok.
- Export widget testleri rendering progress, iptal, ayrı hata kartı/tekrar dene
  ve başarı ekranına yönlendirmeyi doğruluyor.
- Editor widget testleri bütün kategori etiketlerini, disabled undo/redo,
  önce/sonra semantics, dust/date/frame/crop kontrollerini ve tümünü sıfırla
  onay iletişimini doğruluyor.
- Settings widget testleri export/metadata/haptic/lisans/sürüm satırlarını,
  metadata kalıcılığını ve onboarding'in üç sayfasını doğruluyor.
- Draft widget testleri kart metadata/edited rozetini, altı menü eylemini,
  export yokken disabled paylaşım açıklamasını ve silme onayını doğruluyor.
- Repository testi duplicate işleminin yeni id, ayrı klasör ve bağımsız
  original/preview/thumbnail dosyaları ürettiğini doğruluyor.
- Son doğrulama: `flutter analyze` temiz; `flutter test` 72/72 başarılı;
  `flutter build apk --debug` başarılı.

## Release yeniden doğrulaması — 28 Temmuz 2026

- `pubspec.yaml` açıklaması ve `README.md` üretim uygulamasını doğru anlatacak
  şekilde başlangıç Flutter metninden temizlendi.
- `flutter pub get`: başarılı.
- `dart format .`: 54 dosya, değişiklik yok.
- `flutter analyze`: başarılı, `No issues found`.
- `flutter test`: başarılı, 72/72.
- `flutter build apk --debug`: başarılı.
- Debug APK: `build/app/outputs/flutter-apk/app-debug.apk`,
  `219.680.066` bayt,
  SHA-256 `4BFC84AD1B664A6CA37EF0E2EA8DA7E95FA6802E8FEC89651CBF242FC3103612`.
- `scripts/check_16kb_page_size.ps1`: başarılı; APK içindeki native
  kütüphaneler dahil 16 KB zip alignment doğrulandı.
- `scripts/check_merged_manifest_permissions.ps1`: başarılı; geniş medya
  okuma/yönetim izinleri yok, legacy yazma izni API 28 ile sınırlı.
- Upload keystore yok; güvenli signing kuralı gereği release AAB üretilmedi.
- Android cihaz bağlı değil; kamera, MediaStore, paylaşım, process-death ve
  48/108 MP senaryoları `DEVICE_TESTS.md` ile fiziksel cihaz doğrulamasında.
- Açık P0: Orijinal kalite yolu hâlâ Dart `image` decoder ile tam bitmap açıyor.
  Standart/yüksek profiller native downsample kullanıyor; fakat 48/108 MP
  orijinal profil için disk-backed/tile native renderer tamamlanmadan düşük
  bellek cihazlarında OOM riski kapatılmış sayılmamalıdır.

## Original tile domain temeli — 28 Temmuz 2026

- `ExportMemoryPlan`, quarter-turn sonrasında değişen çıktı eksenlerini doğru
  hesaplıyor; önceki 90°/270° genişlik clamp hatası giderildi.
- Bellek bütçesine göre 256/512/1024/2048 tile politikası, üç eşzamanlı RGBA
  çalışma tamponu ve disk-backed ham yüzey boyutu açıkça modelleniyor.
- Tile iterator çıktıyı boşluksuz, çakışmasız ve sınır taşması olmadan kaplıyor.
- Döndürülmüş normalize crop rectini kaynak koordinatlarına geri eşleyen saf
  dönüşüm eklendi.
- Yeni testler: quarter-turn boyutları, tile kapsama alanı, ham yüzey hesabı ve
  clockwise/counter-clockwise crop→source mapping.
- Ara doğrulama: `flutter analyze` temiz; hedef test dosyası 20/20 başarılı.
- Native region decode + disk-backed encode entegrasyonu hâlâ tamamlanmadığı
  için original profil P0 açık kalmaya devam ediyor.

## Ayarlar dış eylemleri — 28 Temmuz 2026

- Ayarlardaki dokunsal geri bildirim terimi Türkçeleştirildi.
- Gerçek e-posta oluşturucu açan “Geri bildirim gönder”, paket kimliğinin
  Play Store sayfasını uygulama/web fallback ile açan “Play Store’da
  değerlendir” ve sürüm/gizlilik özetli “Hakkında” eylemleri eklendi.
- Repository’de doğrulanmış destek e-postası bulunmadığından alıcı adresi
  uydurulmadı; kullanıcı e-posta uygulamasında alıcıyı seçer. Konu, uygulama
  sürümü ve platform bilgisi otomatik doldurulur.
- Store URI ve web URL tek `AppLinks` config kaynağında tutuluyor.
- Widget testi üç yeni ayar satırını; method-channel testleri store URL
  sözleşmesini ve feedback gövdesini doğruluyor.
- `flutter analyze`, hedef testler ve Kotlin dahil debug APK derlemesi başarılı.

## Native original tile renderer — 28 Temmuz 2026

- Android 11+ orijinal kalite export artık Dart `image` tam decode yoluna
  girmiyor.
- Kotlin `BitmapRegionDecoder`, EXIF orientation + quarter-turn + gerçek crop
  ters koordinat dönüşümüyle yalnız o anki kaynak bölgesini decode ediyor.
- Tile boyutu cihaz memory class değerine göre 512/1024/2048 seçiliyor; her tile
  işlendiğinde bitmap'ler `recycle` ediliyor.
- Renk, sun ray, light leak, vinyet, global koordinatlı deterministic grain,
  dust/scratch, frame ve en son date stamp tile üzerinde uygulanıyor.
- Çıktı tam bitmap yerine uygulama cache'inde disk-backed RGBA `mmap` yüzeyine
  yazılıyor. NDK C++ `AndroidBitmap_compress`, yüzeyi JPEG/PNG olarak callback
  ile `.tmp` dosyasına akıtıyor; başarıdan sonra mevcut atomik rename ve
  MediaStore hattı devam ediyor.
- İptal, decode/OOM/native encode hata kodları ve hem RGBA hem encoded yarım
  dosya cleanup'ı mevcut akışa bağlandı.
- Android 10 ve altındaki cihazlarda bellek güvenli NDK encoder API'si olmadığı
  için orijinal profil açık bir Türkçe uyumluluk mesajı verir; standart ve yüksek
  profiller native downsample hattında çalışmaya devam eder.
- CMake/NDK üç ABI için debug APK derlemesi başarılı. Fiziksel 48/108 MP bellek
  kanıtı için kesin matris `DEVICE_TESTS.md` içine eklendi.

## Native entegrasyon sonrası final doğrulama — 28 Temmuz 2026

- `flutter pub get`: başarılı.
- `dart format .`: 57 dosya, değişiklik yok.
- `flutter analyze`: başarılı, `No issues found`.
- `flutter test`: başarılı, 78/78.
- `flutter build apk --debug`: başarılı.
- Debug APK: `build/app/outputs/flutter-apk/app-debug.apk`,
  `193.015.800` bayt,
  SHA-256 `3220E3A41AAEBCDBA2FD7F05EF46BB537E533B14E8D33A67B5D7709E23B73C59`.
- Zipalign `-P 16`: başarılı.
- `libanalog_lab_native.so` arm64-v8a ve x86_64 LOAD segmentleri `0x4000`;
  64-bit ELF 16 KB page-size uyumlu. Armeabi-v7a 32-bit ABI `0x1000` olup
  16 KB cihaz ABI kapsamına girmez.
- Merged manifest: geniş medya okuma/yönetim izni yok; legacy yazma izni yalnız
  `maxSdkVersion=28`.
- Bağlı Android cihaz/emülatör yok; Windows, Chrome ve Edge bulundu. Bu nedenle
  integration/device MediaStore, kamera ve 48/108 MP runtime profili manuel
  cihaz matrisinde kaldı.
- `android/key.properties` ve kök `key.properties` yok. Güvenli signing kuralı
  gereği release AAB üretilmedi.
- Grain/dust/scratch noktaları ve sun-ray variation offset artık preview,
  standart/yüksek CPU export ve native original exportta aynı ortak
  `coordinateEffectNoise(project/effect/variation, x, y)` matematiğinden
  üretiliyor. Dust/scratch scale, rotation ve X/Y transformları preview ve
  export rendererlarına bağlandı; deterministic goldenlar yenilenip tekrar
  karşılaştırıldı.
