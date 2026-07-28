# Fiziksel Cihaz Testleri

Bağlı Android cihaz veya emulator ile:

```text
flutter test integration_test

# Tam fixture editör/export/taslak yaşam döngüsü
flutter test integration_test/editor_export_flow_test.dart -d <ANDROID_DEVICE_ID>
flutter run
```

Manuel akış: fotoğraf seç → taslak oluştur → preset/renk/ışık/tarih/çerçeve →
crop/döndür → undo/redo → JPEG ve PNG export → galeride aç → paylaş → taslağı
yeniden aç. Android 28 ve 29+ üzerinde depolama izni/MediaStore ayrıca
doğrulanmalıdır.
