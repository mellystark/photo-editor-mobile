import 'dart:io';

import 'package:analog_lab/data/database/app_database.dart';
import 'package:analog_lab/data/database/database_provider.dart';
import 'package:analog_lab/domain/models/editor_session.dart';
import 'package:analog_lab/domain/models/imported_photo.dart';
import 'package:analog_lab/features/editor/presentation/editor_page.dart';
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;

void main() {
  testWidgets('editör kategorileri, undo ve önce/sonra erişilebilirdir', (
    tester,
  ) async {
    await _pumpEditor(tester);
    for (final String label in <String>[
      'Filtreler',
      'Güneş',
      'Toz',
      'Çizik',
      'Ayarlar',
      'Film',
      'Işık',
      'Tarih',
      'Çerçeve',
      'Kırp',
    ]) {
      expect(find.text(label), findsOneWidget);
    }
    final IconButton undo = tester.widget<IconButton>(
      find.ancestor(
        of: find.byTooltip('Geri al'),
        matching: find.byType(IconButton),
      ),
    );
    final IconButton redo = tester.widget<IconButton>(
      find.ancestor(
        of: find.byTooltip('Yinele'),
        matching: find.byType(IconButton),
      ),
    );
    expect(undo.onPressed, isNull);
    expect(redo.onPressed, isNull);
    expect(
      find.bySemanticsLabel('Önce ve sonra karşılaştırması'),
      findsOneWidget,
    );
  });

  testWidgets('dust, date, frame ve crop sekmeleri gerçek kontrolleri açar', (
    tester,
  ) async {
    await _pumpEditor(tester);

    await _tapTool(tester, 'Toz');
    await tester.pumpAndSettle();
    expect(find.text('Hafif Toz'), findsOneWidget);
    await tester.tap(find.text('Hafif Toz'));
    await tester.pump();
    expect(find.text('Fotoğraf üzerinde taşı'), findsOneWidget);

    await _tapTool(tester, 'Tarih');
    await tester.pumpAndSettle();
    expect(find.byType(SwitchListTile), findsOneWidget);

    await _tapTool(tester, 'Çerçeve');
    await tester.pumpAndSettle();
    expect(find.text('Polaroid'), findsWidgets);

    await _tapTool(tester, 'Kırp');
    await tester.pumpAndSettle();
    expect(find.text('1:1'), findsOneWidget);
    expect(find.text('Sola 90°'), findsOneWidget);
    expect(find.text('Sağa 90°'), findsOneWidget);
  });

  testWidgets('tümünü sıfırla doğrulama iletişimi gösterir', (tester) async {
    await _pumpEditor(tester);
    await tester.tap(find.byTooltip('Daha fazla'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Tümünü Sıfırla'));
    await tester.pumpAndSettle();

    expect(find.text('Tüm düzenlemeler kaldırılsın mı?'), findsOneWidget);
    expect(
      find.text('Bu işlem fotoğrafı orijinal hâline döndürür.'),
      findsOneWidget,
    );
    expect(find.text('Vazgeç'), findsOneWidget);
    expect(find.text('Sıfırla'), findsOneWidget);
  });
}

Future<void> _tapTool(WidgetTester tester, String label) async {
  final Finder tool = find.text(label);
  await tester.ensureVisible(tool);
  await tester.pumpAndSettle();
  await tester.tap(tool);
  await tester.pumpAndSettle();
}

Future<void> _pumpEditor(WidgetTester tester) async {
  tester.view.physicalSize = const Size(480, 1000);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
  final String fixturePath = p.join(
    Directory.current.path,
    'test',
    'goldens',
    'editor_original.png',
  );
  final AppDatabase database = AppDatabase(NativeDatabase.memory());
  addTearDown(() async {
    await database.close();
  });
  final ImportedPhoto photo = ImportedPhoto(
    projectId: 'editor-widget-project',
    originalPath: fixturePath,
    previewPath: fixturePath,
    thumbnailPath: fixturePath,
    originalFileName: 'fixture.png',
    width: 24,
    height: 32,
    importedAt: DateTime(2026, 7, 27),
  );
  await tester.pumpWidget(
    ProviderScope(
      overrides: [appDatabaseProvider.overrideWithValue(database)],
      child: MaterialApp(
        home: EditorPage(
          session: EditorSession(photo: photo, initialRecipeJson: '{}'),
        ),
      ),
    ),
  );
  await tester.pump();
}
