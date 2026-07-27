# Android Release Signing

1. Upload keystore'u güvenli ve repository dışı bir konumda oluşturun.
2. `android/key.properties.example` dosyasını `android/key.properties` olarak
   kopyalayın ve gerçek değerleri yerel olarak doldurun.
3. `storeFile` değerini keystore'un göreli veya mutlak yoluna ayarlayın.
4. `flutter build appbundle --release` çalıştırın.
5. Keystore ve parolaları parola yöneticisi/yedek kasasında saklayın.

`key.properties`, `*.jks` ve `*.keystore` git tarafından yok sayılır.
