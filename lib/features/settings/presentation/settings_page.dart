import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../export/domain/export_models.dart';
import '../application/settings_store.dart';
import '../application/external_actions.dart';

class SettingsPage extends StatefulWidget {
  const SettingsPage({super.key});

  @override
  State<SettingsPage> createState() => _SettingsPageState();
}

class _SettingsPageState extends State<SettingsPage> {
  static const ExternalActions _externalActions = ExternalActions();
  ExportQuality _quality = ExportQuality.high;
  ExportFormat _format = ExportFormat.jpeg;
  bool _haptic = true;
  bool _preserveDate = true;
  bool _removeLocation = true;
  String _version = '1.0.0';

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    final PackageInfo package = await PackageInfo.fromPlatform();
    if (!mounted) return;
    setState(() {
      _quality = ExportQuality.values.firstWhere(
        (value) => value.name == prefs.getString(SettingsStore.qualityKey),
        orElse: () => ExportQuality.high,
      );
      _format = ExportFormat.values.firstWhere(
        (value) => value.name == prefs.getString(SettingsStore.formatKey),
        orElse: () => ExportFormat.jpeg,
      );
      _haptic = prefs.getBool(SettingsStore.hapticKey) ?? true;
      _preserveDate = prefs.getBool(SettingsStore.preserveDateKey) ?? true;
      _removeLocation = prefs.getBool(SettingsStore.removeLocationKey) ?? true;
      _version = '${package.version}+${package.buildNumber}';
    });
  }

  Future<void> _setString(String key, String value) async {
    await (await SharedPreferences.getInstance()).setString(key, value);
  }

  Future<void> _setBool(String key, bool value) async {
    await (await SharedPreferences.getInstance()).setBool(key, value);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Ayarlar')),
      body: SafeArea(
        child: ListView(
          children: [
            ListTile(
              title: const Text('Varsayılan export kalitesi'),
              trailing: DropdownButton<ExportQuality>(
                value: _quality,
                items: ExportQuality.values
                    .map(
                      (value) => DropdownMenuItem(
                        value: value,
                        child: Text(value.label),
                      ),
                    )
                    .toList(),
                onChanged: (value) {
                  if (value == null) return;
                  setState(() => _quality = value);
                  _setString(SettingsStore.qualityKey, value.name);
                },
              ),
            ),
            ListTile(
              title: const Text('Varsayılan dosya formatı'),
              trailing: DropdownButton<ExportFormat>(
                value: _format,
                items: ExportFormat.values
                    .map(
                      (value) => DropdownMenuItem(
                        value: value,
                        child: Text(value.label),
                      ),
                    )
                    .toList(),
                onChanged: (value) {
                  if (value == null) return;
                  setState(() => _format = value);
                  _setString(SettingsStore.formatKey, value.name);
                },
              ),
            ),
            SwitchListTile(
              title: const Text('Dokunsal geri bildirim'),
              value: _haptic,
              onChanged: (value) {
                setState(() => _haptic = value);
                _setBool(SettingsStore.hapticKey, value);
              },
            ),
            SwitchListTile(
              title: const Text('Çekim tarihini koru'),
              value: _preserveDate,
              onChanged: (value) {
                setState(() => _preserveDate = value);
                _setBool(SettingsStore.preserveDateKey, value);
              },
            ),
            SwitchListTile(
              title: const Text('Konum bilgisini kaldır'),
              subtitle: const Text('Varsayılan ve önerilen'),
              value: _removeLocation,
              onChanged: (value) {
                setState(() => _removeLocation = value);
                _setBool(SettingsStore.removeLocationKey, value);
              },
            ),
            ListTile(
              title: const Text('Onboarding’i yeniden göster'),
              onTap: () => context.pushNamed('onboarding'),
            ),
            ListTile(
              title: const Text('Gizlilik politikası'),
              onTap: () => context.pushNamed('privacy'),
            ),
            ListTile(
              title: const Text('Açık kaynak lisansları'),
              onTap: () => showLicensePage(
                context: context,
                applicationName: 'Analog Lab',
                applicationVersion: _version,
              ),
            ),
            ListTile(
              title: const Text('Uygulama sürümü'),
              subtitle: Text(_version),
            ),
            ListTile(
              leading: const Icon(Icons.feedback_outlined),
              title: const Text('Geri bildirim gönder'),
              subtitle: const Text(
                'E-posta uygulamanızda cihaz bilgileriyle taslak oluşturur',
              ),
              onTap: () => _runExternalAction(
                () => _externalActions.sendFeedback(
                  applicationVersion: _version,
                  platformVersion: Platform.operatingSystemVersion,
                ),
              ),
            ),
            ListTile(
              leading: const Icon(Icons.star_outline),
              title: const Text('Play Store’da değerlendir'),
              onTap: () =>
                  _runExternalAction(_externalActions.openStoreListing),
            ),
            ListTile(
              leading: const Icon(Icons.info_outline),
              title: const Text('Hakkında'),
              onTap: _showAbout,
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _runExternalAction(Future<void> Function() action) async {
    try {
      await action();
    } on PlatformException {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Bu işlem için uygun bir uygulama bulunamadı.'),
        ),
      );
    }
  }

  void _showAbout() {
    showAboutDialog(
      context: context,
      applicationName: 'Analog Lab',
      applicationVersion: _version,
      applicationLegalese:
          'Fotoğraflar yalnızca cihazınızda işlenir. '
          'Hesap, reklam ve analytics kullanılmaz.',
      children: const <Widget>[
        SizedBox(height: 12),
        Text(
          'Vintage renkler, prosedürel film efektleri, tarih damgası ve '
          'çerçevelerle çevrimdışı fotoğraf düzenleyici.',
        ),
      ],
    );
  }
}
