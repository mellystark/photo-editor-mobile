import 'dart:async';

import 'package:analog_lab/data/database/app_database.dart';
import 'package:analog_lab/data/database/database_provider.dart';
import 'package:analog_lab/domain/models/edit_recipe.dart';
import 'package:analog_lab/domain/models/editor_session.dart';
import 'package:analog_lab/domain/models/imported_photo.dart';
import 'package:analog_lab/features/export/application/export_service.dart';
import 'package:analog_lab/features/export/domain/export_models.dart';
import 'package:analog_lab/features/export/presentation/export_page.dart';
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues(const <String, Object>{});
  });

  testWidgets('export rendering aşamasını ve iptal eylemini gösterir', (
    tester,
  ) async {
    final Completer<ExportResult> pending = Completer<ExportResult>();
    final _FakeExportService service = _FakeExportService(
      handler:
          ({
            required onStateChanged,
            required options,
            required cancellationToken,
          }) {
            onStateChanged?.call(
              const ExportState(stage: ExportStage.rendering, progress: .42),
            );
            return pending.future;
          },
    );
    await _pumpExport(tester, service);
    await tester.tap(find.text('Kaydet'));
    await tester.pump();

    expect(find.byType(LinearProgressIndicator), findsOneWidget);
    expect(find.text('Efektler uygulanıyor…'), findsOneWidget);
    expect(find.text('İptal'), findsOneWidget);

    await tester.tap(find.text('İptal'));
    await tester.pump();
    expect(find.text('Dışa aktarma iptal ediliyor…'), findsOneWidget);
    pending.completeError(const ExportException('Dışa aktarma iptal edildi.'));
    await tester.pump();
  });

  testWidgets('export hatası ayrı kart ve tekrar dene eylemi gösterir', (
    tester,
  ) async {
    final _FakeExportService service = _FakeExportService(
      handler:
          ({
            required onStateChanged,
            required options,
            required cancellationToken,
          }) async {
            throw const ExportException('Fixture depolama hatası');
          },
    );
    await _pumpExport(tester, service);
    await tester.tap(find.text('Kaydet'));
    await tester.pump();

    expect(find.text('Fixture depolama hatası'), findsOneWidget);
    expect(find.text('Tekrar Dene'), findsOneWidget);
    expect(find.text('Uygulama Ayarlarını Aç'), findsOneWidget);
  });

  testWidgets('başarılı export ayrı sonuç ekranına yönlendirir', (
    tester,
  ) async {
    final _FakeExportService service = _FakeExportService(
      handler:
          ({
            required onStateChanged,
            required options,
            required cancellationToken,
          }) async {
            return const ExportResult(
              filePath: '/cache/fixture.jpg',
              displayName: 'fixture.jpg',
              format: ExportFormat.jpeg,
              width: 2048,
              height: 1536,
            );
          },
    );
    await _pumpExport(tester, service);
    await tester.tap(find.text('Kaydet'));
    await tester.pumpAndSettle();

    expect(find.text('Fotoğraf kaydedildi'), findsNWidgets(2));
    expect(find.text('fixture.jpg'), findsOneWidget);
    expect(find.text('JPEG • 2048 × 1536'), findsOneWidget);
  });
}

Future<void> _pumpExport(WidgetTester tester, ExportService service) async {
  final AppDatabase database = AppDatabase(NativeDatabase.memory());
  addTearDown(database.close);
  final ImportedPhoto photo = ImportedPhoto(
    projectId: 'export-widget-project',
    originalPath: '/fixture/original.jpg',
    previewPath: '/fixture/preview.jpg',
    thumbnailPath: '/fixture/thumbnail.jpg',
    originalFileName: 'fixture.jpg',
    width: 2048,
    height: 1536,
    importedAt: DateTime(2026, 7, 27),
  );
  await tester.pumpWidget(
    ProviderScope(
      overrides: [appDatabaseProvider.overrideWithValue(database)],
      child: MaterialApp(
        home: ExportPage(
          session: EditorSession(photo: photo, initialRecipeJson: '{}'),
          recipe: EditRecipe.initial(),
          service: service,
        ),
      ),
    ),
  );
  await tester.pump();
}

typedef _ExportHandler =
    Future<ExportResult> Function({
      required ValueChanged<ExportState>? onStateChanged,
      required ExportOptions options,
      required ExportCancellationToken? cancellationToken,
    });

class _FakeExportService extends ExportService {
  const _FakeExportService({required this.handler});

  final _ExportHandler handler;

  @override
  Future<ExportResult> renderAndSave({
    required String originalPath,
    required String projectId,
    required EditRecipe recipe,
    required ExportOptions options,
    ValueChanged<ExportState>? onStateChanged,
    ExportCancellationToken? cancellationToken,
  }) {
    return handler(
      onStateChanged: onStateChanged,
      options: options,
      cancellationToken: cancellationToken,
    );
  }

  @override
  Future<void> openAppSettings() async {}
}
