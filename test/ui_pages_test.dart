import 'package:analog_lab/features/export/application/export_service.dart';
import 'package:analog_lab/features/export/domain/export_models.dart';
import 'package:analog_lab/features/export/presentation/export_page.dart';
import 'package:analog_lab/features/onboarding/presentation/onboarding_page.dart';
import 'package:analog_lab/features/settings/presentation/privacy_page.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('onboarding ilk sayfa ve Atla erişimini gösterir', (
    tester,
  ) async {
    await tester.pumpWidget(const MaterialApp(home: OnboardingPage()));
    expect(find.text('Analog görünümünü seç'), findsOneWidget);
    expect(find.text('Atla'), findsOneWidget);
    expect(find.text('İleri'), findsOneWidget);
  });

  testWidgets('gizlilik ekranı yerel işleme taahhüdünü gösterir', (
    tester,
  ) async {
    await tester.pumpWidget(const MaterialApp(home: PrivacyPage()));
    expect(find.text('Gizlilik Politikası'), findsOneWidget);
    expect(
      find.textContaining('yalnızca cihaz üzerinde işler'),
      findsOneWidget,
    );
    expect(find.textContaining('analytics'), findsOneWidget);
  });

  testWidgets('export başarı ekranı çıktı bilgisi ve dört eylem gösterir', (
    tester,
  ) async {
    const ExportResult result = ExportResult(
      filePath: 'C:/tmp/output.jpg',
      displayName: 'AnalogLab_test.jpg',
      format: ExportFormat.jpeg,
      width: 4096,
      height: 3072,
    );
    await tester.pumpWidget(
      const MaterialApp(
        home: ExportResultPage(result: result, service: ExportService()),
      ),
    );
    expect(find.text('Fotoğraf kaydedildi'), findsNWidgets(2));
    expect(find.text('AnalogLab_test.jpg'), findsOneWidget);
    expect(find.text('JPEG • 4096 × 3072'), findsOneWidget);
    expect(find.text('Galeride Aç'), findsOneWidget);
    expect(find.text('Paylaş'), findsOneWidget);
    expect(find.text('Yeni Fotoğraf Düzenle'), findsOneWidget);
    expect(find.text('Projeye Dön'), findsOneWidget);
  });

  testWidgets('gizlilik ekranı 2x metin ölçeğinde taşmaz', (tester) async {
    tester.view.physicalSize = const Size(360, 640);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      const MaterialApp(
        home: MediaQuery(
          data: MediaQueryData(textScaler: TextScaler.linear(2)),
          child: PrivacyPage(),
        ),
      ),
    );
    expect(tester.takeException(), isNull);
  });
}
