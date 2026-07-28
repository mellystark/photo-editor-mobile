import 'package:analog_lab/features/onboarding/presentation/onboarding_page.dart';
import 'package:analog_lab/features/settings/application/settings_store.dart';
import 'package:analog_lab/features/settings/presentation/settings_page.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues(const <String, Object>{});
    PackageInfo.setMockInitialValues(
      appName: 'Analog Lab',
      packageName: 'com.melikecakmakoglu.analog_lab',
      version: '1.0.0',
      buildNumber: '1',
      buildSignature: '',
    );
  });

  testWidgets('ayarlar export, metadata, haptic, lisans ve sürümü gösterir', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(480, 1100);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(const MaterialApp(home: SettingsPage()));
    await tester.pumpAndSettle();

    expect(find.text('Varsayılan export kalitesi'), findsOneWidget);
    expect(find.text('Varsayılan dosya formatı'), findsOneWidget);
    expect(find.text('Dokunsal geri bildirim'), findsOneWidget);
    expect(find.text('Çekim tarihini koru'), findsOneWidget);
    expect(find.text('Konum bilgisini kaldır'), findsOneWidget);
    expect(find.text('Açık kaynak lisansları'), findsOneWidget);
    expect(find.text('1.0.0+1'), findsOneWidget);
    expect(find.text('Geri bildirim gönder'), findsOneWidget);
    expect(find.text('Play Store’da değerlendir'), findsOneWidget);
    expect(find.text('Hakkında'), findsOneWidget);
  });

  testWidgets('metadata anahtarları cihaz tercihine kaydedilir', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(480, 1100);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(const MaterialApp(home: SettingsPage()));
    await tester.pumpAndSettle();

    final Finder switches = find.byType(SwitchListTile);
    expect(switches, findsNWidgets(3));
    await tester.tap(switches.at(1));
    await tester.tap(switches.at(2));
    await tester.pump();

    final SharedPreferences preferences = await SharedPreferences.getInstance();
    expect(preferences.getBool(SettingsStore.preserveDateKey), isFalse);
    expect(preferences.getBool(SettingsStore.removeLocationKey), isFalse);
  });

  testWidgets('onboarding üç sayfası ve Başla eylemi erişilebilirdir', (
    tester,
  ) async {
    await tester.pumpWidget(const MaterialApp(home: OnboardingPage()));
    expect(find.text('Analog görünümünü seç'), findsOneWidget);

    await tester.tap(find.text('İleri'));
    await tester.pumpAndSettle();
    expect(find.text('Işık, tarih ve çerçeve ekle'), findsOneWidget);

    await tester.tap(find.text('İleri'));
    await tester.pumpAndSettle();
    expect(find.text('Yüksek kalitede kaydet ve paylaş'), findsOneWidget);
    expect(find.text('Başla'), findsOneWidget);
  });
}
