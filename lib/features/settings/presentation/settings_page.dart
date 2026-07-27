import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../export/domain/export_models.dart';
import '../application/settings_store.dart';

class SettingsPage extends StatefulWidget {
  const SettingsPage({super.key});

  @override
  State<SettingsPage> createState() => _SettingsPageState();
}

class _SettingsPageState extends State<SettingsPage> {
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
              title: const Text('Haptic feedback'),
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
          ],
        ),
      ),
    );
  }
}
