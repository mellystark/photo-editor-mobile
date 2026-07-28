import 'package:analog_lab/data/database/app_database.dart';
import 'package:analog_lab/data/repositories/project_repository.dart';
import 'package:analog_lab/features/projects/presentation/projects_page.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets(
    'taslak kartı bilgileri ve tüm gerçek menü eylemlerini gösterir',
    (tester) async {
      await _pumpProjects(tester);
      expect(find.text('Analog Yaz'), findsOneWidget);
      expect(find.text('Düzenlendi'), findsOneWidget);
      expect(find.textContaining('Son düzenleme:'), findsOneWidget);

      await _openMenu(tester);
      for (final String item in <String>[
        'Aç',
        'Yeniden Adlandır',
        'Kopyala',
        'Dışa Aktar',
        'Paylaşmak için önce dışa aktar',
        'Sil',
      ]) {
        expect(find.text(item), findsOneWidget);
      }
      final PopupMenuItem<String> shareItem = tester
          .widget<PopupMenuItem<String>>(
            find.byWidgetPredicate(
              (widget) =>
                  widget is PopupMenuItem<String> && widget.value == 'share',
            ),
          );
      expect(shareItem.enabled, isFalse);
    },
  );

  testWidgets('taslak silme eylemi geri dönülebilir onay ister', (
    tester,
  ) async {
    await _pumpProjects(tester);
    await _openMenu(tester);
    await tester.tap(find.text('Sil'));
    await tester.pumpAndSettle();
    expect(find.text('Taslak silinsin mi?'), findsOneWidget);
    expect(find.text('Vazgeç'), findsOneWidget);
    await tester.tap(find.text('Vazgeç'));
    await tester.pumpAndSettle();
    expect(find.text('Analog Yaz'), findsOneWidget);
  });
}

Future<void> _openMenu(WidgetTester tester) async {
  await tester.tap(find.byTooltip('Taslak işlemleri'));
  await tester.pumpAndSettle();
}

Future<void> _pumpProjects(WidgetTester tester) async {
  tester.view.physicalSize = const Size(480, 900);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
  final DateTime date = DateTime(2026, 7, 27, 18, 42);
  final Project project = Project(
    id: 'fixture-project',
    title: 'Analog Yaz',
    originalImagePath: '/fixture/original.jpg',
    previewImagePath: '/fixture/preview.jpg',
    thumbnailImagePath: '/fixture/thumbnail.jpg',
    originalFileName: 'fixture.jpg',
    imageWidth: 4000,
    imageHeight: 3000,
    recipeJson: '{"presetId":"golden_hour"}',
    createdAt: date,
    updatedAt: date,
    lastOpenedAt: date,
  );
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        draftsProvider.overrideWith((_) => Stream.value(<Project>[project])),
      ],
      child: const MaterialApp(home: ProjectsPage()),
    ),
  );
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 200));
}
