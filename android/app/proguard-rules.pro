# Flutter embedding ve plugin sınıfları Android manifest / generated
# registrant üzerinden erişildiği için isimleri release shrink sırasında korunur.
-keep class io.flutter.** { *; }
-keep class io.flutter.plugins.** { *; }
-dontwarn io.flutter.embedding.**
