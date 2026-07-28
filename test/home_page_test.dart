import 'dart:async';
import 'dart:io';

import 'package:analog_lab/data/database/app_database.dart';
import 'package:analog_lab/data/database/database_provider.dart';
import 'package:analog_lab/data/repositories/preset_repository.dart';
import 'package:analog_lab/data/repositories/project_repository.dart';
import 'package:analog_lab/data/services/photo_import_service.dart';
import 'package:analog_lab/domain/models/imported_photo.dart';
import 'package:analog_lab/features/home/presentation/home_page.dart';
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;

void main() {
  testWidgets('ana ekran taslak empty state ve iki gerçek CTA gösterir', (
    tester,
  ) async {
    await _pumpHome(tester, drafts: Stream.value(const <Project>[]));
    expect(find.text('Henüz bir analog anın yok.'), findsOneWidget);
    expect(
      find.text('Bir fotoğraf seçerek ilk düzenlemeni oluştur.'),
      findsOneWidget,
    );
    expect(find.text('Galeriden fotoğraf seç'), findsOneWidget);
    expect(find.text('Kamerayla çek'), findsOneWidget);
  });

  testWidgets('ana ekran taslak loading durumunu gösterir', (tester) async {
    final StreamController<List<Project>> loading =
        StreamController<List<Project>>();
    addTearDown(loading.close);
    await _pumpHome(tester, drafts: loading.stream);
    expect(find.byType(CircularProgressIndicator), findsOneWidget);
  });

  testWidgets('ana ekran taslak hata durumunda tekrar dene sunar', (
    tester,
  ) async {
    await _pumpHome(
      tester,
      drafts: Stream<List<Project>>.error(StateError('fixture error')),
    );
    await tester.pump();
    expect(find.text('Taslaklar yüklenemedi.'), findsOneWidget);
    expect(find.text('Tekrar Dene'), findsOneWidget);
  });
}

Future<void> _pumpHome(
  WidgetTester tester, {
  required Stream<List<Project>> drafts,
}) async {
  tester.view.physicalSize = const Size(800, 1400);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
  final AppDatabase database = AppDatabase(NativeDatabase.memory());
  final Directory temporary = Directory.systemTemp.createTempSync(
    'analog_lab_home_test_',
  );
  final Directory projectsRoot = Directory(p.join(temporary.path, 'projects'));
  addTearDown(() async {
    await database.close();
    if (await temporary.exists()) await temporary.delete(recursive: true);
  });

  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        appDatabaseProvider.overrideWithValue(database),
        photoImportServiceProvider.overrideWithValue(
          _FakePhotoImportService(projectsRoot),
        ),
        draftCountProvider.overrideWith((_) => Stream.value(0)),
        draftsProvider.overrideWith((_) => drafts),
        customPresetsProvider.overrideWith(
          (_) => Stream.value(const <Preset>[]),
        ),
      ],
      child: const MaterialApp(home: HomePage()),
    ),
  );
  await tester.pump();
}

class _FakePhotoImportService extends PhotoImportService {
  _FakePhotoImportService(this.root);

  final Directory root;

  @override
  Future<Directory> projectRootDirectory() async => root;

  @override
  Future<ImportedPhoto?> recoverLostPhoto() async => null;
}
