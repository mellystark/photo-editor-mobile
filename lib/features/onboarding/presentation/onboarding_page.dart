import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../settings/application/settings_store.dart';

class OnboardingPage extends StatefulWidget {
  const OnboardingPage({super.key});

  @override
  State<OnboardingPage> createState() => _OnboardingPageState();
}

class _OnboardingPageState extends State<OnboardingPage> {
  final PageController _controller = PageController();
  int _page = 0;

  static const _pages = <(IconData, String, String)>[
    (
      Icons.filter_vintage,
      'Analog görünümünü seç',
      'Vintage presetler ve renk ayarlarıyla kendi görünümünü oluştur.',
    ),
    (
      Icons.auto_awesome,
      'Işık, tarih ve çerçeve ekle',
      'Prosedürel efektlerle anına karakter kat.',
    ),
    (
      Icons.high_quality,
      'Yüksek kalitede kaydet ve paylaş',
      'Fotoğraflar cihazında işlenir; sunucuya gönderilmez.',
    ),
  ];

  Future<void> _finish() async {
    await const SettingsStore().setOnboardingCompleted(true);
    if (mounted) context.goNamed('home');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        actions: [TextButton(onPressed: _finish, child: const Text('Atla'))],
      ),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: PageView.builder(
                controller: _controller,
                itemCount: _pages.length,
                onPageChanged: (value) => setState(() => _page = value),
                itemBuilder: (_, index) {
                  final page = _pages[index];
                  return Semantics(
                    label: '${index + 1} / ${_pages.length}: ${page.$2}',
                    child: Padding(
                      padding: const EdgeInsets.all(32),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(page.$1, size: 96),
                          const SizedBox(height: 32),
                          Text(
                            page.$2,
                            textAlign: TextAlign.center,
                            style: Theme.of(context).textTheme.headlineMedium,
                          ),
                          const SizedBox(height: 16),
                          Text(page.$3, textAlign: TextAlign.center),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(24),
              child: FilledButton(
                onPressed: _page == _pages.length - 1
                    ? _finish
                    : () => _controller.nextPage(
                        duration: const Duration(milliseconds: 250),
                        curve: Curves.easeOut,
                      ),
                child: Text(_page == _pages.length - 1 ? 'Başla' : 'İleri'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
