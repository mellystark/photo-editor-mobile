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

## 48/108 MP native tile export

Android 11 veya üzeri, tercihen 6 GB ve 8 GB RAM sınıfından iki fiziksel cihazda:

1. EXIF orientation değeri 1, 3, 6 ve 8 olan en az birer 48 MP JPEG hazırlayın.
2. Bir 108 MP JPEG ile bir şeffaf PNG ekleyin.
3. Her fixture için quarter-turn `0/1/2/3`, tam crop ve merkez dışı crop deneyin.
4. Orijinal çözünürlükte önce JPEG, sonra PNG export edin.
5. Export sırasında İptal’e basın; `.rgba.tmp`, çıktı `.tmp` ve yarım MediaStore
   kaydı kalmadığını doğrulayın.
6. Aynı tarifi yeniden export edin; çözünürlük, crop, rotation, efekt seed'i,
   çerçeve ve çerçevenin üstündeki tarih konumunu preview ile karşılaştırın.
7. Android Studio Memory Profiler ile Java/Kotlin heap'in hiçbir anda tam kaynak
   RGBA boyutuna çıkmadığını doğrulayın. Beklenen heap üst sınırı yaklaşık üç
   tile'dır; tam çıktı `cache/*.rgba.tmp` disk-backed mmap yüzeyidir.
8. Test sırasında boş alanı çıktı ham yüzey boyutunun altına düşürüp Türkçe
   düşük depolama hatasını doğrulayın.

Kesin komutlar:

```text
flutter devices
flutter test integration_test/editor_export_flow_test.dart -d <ANDROID_DEVICE_ID>
flutter run --profile -d <ANDROID_DEVICE_ID>
adb shell run-as com.melikecakmakoglu.analog_lab ls -la cache
```
