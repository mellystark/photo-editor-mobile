import 'package:flutter/material.dart';

class PrivacyPage extends StatelessWidget {
  const PrivacyPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Gizlilik Politikası')),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(24),
          children: const [
            Text(
              'Gizliliğiniz',
              style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold),
            ),
            SizedBox(height: 16),
            Text(
              'Analog Lab fotoğrafları yalnızca cihaz üzerinde işler. '
              'Fotoğraflar hiçbir sunucuya gönderilmez.',
            ),
            SizedBox(height: 12),
            Text(
              'Uygulamada hesap sistemi, reklam, analytics veya kullanıcı '
              'takibi bulunmaz.',
            ),
            SizedBox(height: 12),
            Text(
              'Taslaklar uygulamanın cihaz içi özel alanında tutulur. Taslak '
              'silindiğinde ilgili uygulama içi dosyalar temizlenir.',
            ),
          ],
        ),
      ),
    );
  }
}
