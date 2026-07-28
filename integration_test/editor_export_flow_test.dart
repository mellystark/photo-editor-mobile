import 'dart:io';

import 'package:analog_lab/data/database/app_database.dart';
import 'package:analog_lab/data/database/database_provider.dart';
import 'package:analog_lab/data/repositories/project_repository.dart';
import 'package:analog_lab/domain/models/editor_session.dart';
import 'package:analog_lab/domain/models/imported_photo.dart';
import 'package:analog_lab/domain/models/vintage_preset.dart';
import 'package:analog_lab/features/editor/application/editor_controller.dart';
import 'package:analog_lab/features/editor/domain/light_leak_style.dart';
import 'package:analog_lab/features/editor/domain/photo_frame_style.dart';
import 'package:analog_lab/features/editor/domain/procedural_effect_style.dart';
import 'package:analog_lab/features/export/application/export_service.dart';
import 'package:analog_lab/features/export/domain/export_models.dart';
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as raster;
import 'package:integration_test/integration_test.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('fixture düzenle export et ve taslak yaşam döngüsünü tamamla', (
    tester,
  ) async {
    await tester.pumpWidget(const MaterialApp(home: SizedBox()));
    final Directory root = await getTemporaryDirectory();
    final Directory projectDirectory = await Directory(
      p.join(
        root.path,
        'analog_lab_integration_${DateTime.now().microsecondsSinceEpoch}',
      ),
    ).create(recursive: true);
    addTearDown(() async {
      if (await projectDirectory.exists()) {
        await projectDirectory.delete(recursive: true);
      }
    });

    final raster.Image fixture = raster.Image(width: 320, height: 240);
    for (int y = 0; y < fixture.height; y++) {
      for (int x = 0; x < fixture.width; x++) {
        fixture.setPixelRgba(x, y, x % 256, y % 256, (x + y) % 256, 255);
      }
    }
    final List<int> bytes = raster.encodeJpg(fixture, quality: 96);
    final String originalPath = p.join(projectDirectory.path, 'original.jpg');
    final String previewPath = p.join(projectDirectory.path, 'preview.jpg');
    final String thumbnailPath = p.join(projectDirectory.path, 'thumbnail.jpg');
    await File(originalPath).writeAsBytes(bytes);
    await File(previewPath).writeAsBytes(bytes);
    await File(thumbnailPath).writeAsBytes(bytes);

    final ImportedPhoto photo = ImportedPhoto(
      projectId: p.basename(projectDirectory.path),
      originalPath: originalPath,
      previewPath: previewPath,
      thumbnailPath: thumbnailPath,
      originalFileName: 'fixture.jpg',
      width: fixture.width,
      height: fixture.height,
      importedAt: DateTime.now(),
    );
    final AppDatabase database = AppDatabase(NativeDatabase.memory());
    final ProviderContainer container = ProviderContainer(
      overrides: [appDatabaseProvider.overrideWithValue(database)],
    );
    addTearDown(() async {
      container.dispose();
      await database.close();
    });
    final ProjectRepository projects = container.read(
      projectRepositoryProvider,
    );
    await projects.createDraft(photo);
    final Project project = (await database.findProjectById(photo.projectId))!;
    final EditorSession session = await projects.openDraft(project);
    final EditorController controller = container.read(
      editorControllerProvider(session).notifier,
    );

    controller.applyPreset(builtInVintagePresets[1]);
    controller.beginEditTransaction();
    for (int index = 0; index < 100; index++) {
      controller.updateBrightness(index / 200);
    }
    controller.commitEditTransaction();
    controller.selectLightLeak(builtInLightLeakStyles.first);
    controller.selectProceduralEffect(
      sunRayStyles.first,
      ProceduralEffectKind.sunRay,
    );
    controller.selectProceduralEffect(
      dustStyles.first,
      ProceduralEffectKind.dust,
    );
    controller.selectProceduralEffect(
      scratchStyles.first,
      ProceduralEffectKind.scratch,
    );
    controller.setDateEnabled(true);
    controller.useTodayDate();
    controller.selectPhotoFrame(builtInPhotoFrameStyles.first);
    controller.selectCropRatio('square');
    controller.rotateCropRight();
    controller.undo();
    controller.redo();
    await controller.saveNow();

    final ExportResult result = await const ExportService().renderAndSave(
      originalPath: photo.originalPath,
      projectId: photo.projectId,
      recipe: controller.state.recipe,
      options: const ExportOptions(
        quality: ExportQuality.standard,
        format: ExportFormat.jpeg,
      ),
    );
    expect(await File(result.filePath).exists(), isTrue);
    expect(result.width, greaterThan(0));
    expect(result.height, greaterThan(0));

    final EditorSession reopened = await projects.openDraft(
      (await database.findProjectById(photo.projectId))!,
    );
    expect(reopened.initialRecipeJson, isNot('{}'));
    final Project duplicate = await projects.duplicateDraft(project);
    await projects.renameDraft(duplicate, 'Entegrasyon Kopyası');
    final Project renamed = (await database.findProjectById(duplicate.id))!;
    expect(renamed.title, 'Entegrasyon Kopyası');
    await projects.deleteDraft(renamed);
    expect(await database.findProjectById(duplicate.id), isNull);
  });
}
