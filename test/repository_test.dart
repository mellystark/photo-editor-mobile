import 'dart:io';

import 'package:analog_lab/data/database/app_database.dart';
import 'package:analog_lab/data/repositories/preset_repository.dart';
import 'package:analog_lab/data/repositories/project_repository.dart';
import 'package:analog_lab/domain/models/edit_recipe.dart';
import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;
import 'package:sqlite3/sqlite3.dart' as sqlite;

void main() {
  late AppDatabase database;

  setUp(() {
    database = AppDatabase(NativeDatabase.memory());
  });

  tearDown(() async {
    await database.close();
  });

  group('PresetRepository', () {
    test(
      'built-in presetleri tekil kimlikle tohumlar ve silinmelerini engeller',
      () async {
        final PresetRepository repository = PresetRepository(database);
        await repository.ensureBuiltIns();
        await repository.ensureBuiltIns();
        final List<Preset> presets = await database
            .select(database.presets)
            .get();
        expect(presets, isNotEmpty);
        expect(
          presets.map((preset) => preset.id).toSet(),
          hasLength(presets.length),
        );
        expect(presets.every((preset) => preset.isBuiltIn), isTrue);
        expect(
          () => repository.delete(presets.first),
          throwsA(isA<StateError>()),
        );
      },
    );

    test('özel preset kişisel tarih ve geometriyi kaydetmez', () async {
      final PresetRepository repository = PresetRepository(database);
      final EditRecipe source = EditRecipe.initial().copyWith(
        brightness: .2,
        dateEnabled: true,
        dateText: 'KİŞİSEL',
        cropLeft: .2,
        cropRight: .8,
        rotationQuarterTurns: 3,
      );
      await repository.create(name: '  Benim Presetim  ', source: source);
      final Preset saved = await (database.select(
        database.presets,
      )..where((table) => table.isBuiltIn.equals(false))).getSingle();
      final EditRecipe recipe = EditRecipe.fromJsonString(saved.recipeJson);
      expect(saved.name, 'Benim Presetim');
      expect(recipe.brightness, .2);
      expect(recipe.dateEnabled, isFalse);
      expect(recipe.dateText, isEmpty);
      expect(recipe.cropLeft, 0);
      expect(recipe.cropRight, 1);
      expect(recipe.rotationQuarterTurns, 0);
    });

    test(
      'özel preset yeniden adlandırılır, favorilenir ve sıralanır',
      () async {
        final PresetRepository repository = PresetRepository(database);
        await repository.create(
          name: 'Bir',
          source: EditRecipe.initial().copyWith(brightness: .1),
        );
        await Future<void>.delayed(const Duration(milliseconds: 1));
        await repository.create(
          name: 'İki',
          source: EditRecipe.initial().copyWith(brightness: .2),
        );
        List<Preset> custom = await (database.select(
          database.presets,
        )..where((table) => table.isBuiltIn.equals(false))).get();
        custom.sort((a, b) => a.sortOrder.compareTo(b.sortOrder));
        await repository.rename(custom.first, 'Yeni Ad');
        await repository.toggleFavorite(custom.first);
        await repository.moveCustom(custom.last, custom, -1);

        custom = await (database.select(
          database.presets,
        )..where((table) => table.isBuiltIn.equals(false))).get();
        final Preset renamed = custom.singleWhere(
          (preset) =>
              preset.id ==
              custom.firstWhere((item) => item.name == 'Yeni Ad').id,
        );
        expect(renamed.name, 'Yeni Ad');
        expect(renamed.isFavorite, isTrue);
        custom.sort((a, b) => a.sortOrder.compareTo(b.sortOrder));
        expect(custom.first.name, 'İki');
      },
    );
  });

  group('ProjectRepository cleanup', () {
    test(
      'kayıtsız klasör ve yarım tmp dosyasını güvenli kökte temizler',
      () async {
        final Directory temporary = Directory.systemTemp.createTempSync(
          'analog_lab_cleanup_test_',
        );
        addTearDown(() async {
          if (await temporary.exists()) await temporary.delete(recursive: true);
        });
        final Directory root = Directory(p.join(temporary.path, 'projects'));
        final Directory orphan = Directory(p.join(root.path, 'orphan-project'));
        await orphan.create(recursive: true);
        final File partial = File(p.join(root.path, 'unfinished.tmp'));
        await partial.writeAsString('partial');

        final int removed = await ProjectRepository(
          database,
        ).cleanupOrphans(projectRoot: root, minimumAge: Duration.zero);

        expect(removed, 2);
        expect(await orphan.exists(), isFalse);
        expect(await partial.exists(), isFalse);
      },
    );

    test('projects olmayan geniş bir kökü silmeyi reddeder', () async {
      final Directory unsafeRoot = Directory.systemTemp.createTempSync(
        'analog_lab_unsafe_cleanup_',
      );
      addTearDown(() async {
        if (await unsafeRoot.exists()) {
          await unsafeRoot.delete(recursive: true);
        }
      });
      final File marker = File(p.join(unsafeRoot.path, 'keep.tmp'));
      await marker.writeAsString('keep');

      final int removed = await ProjectRepository(
        database,
      ).cleanupOrphans(projectRoot: unsafeRoot, minimumAge: Duration.zero);

      expect(removed, 0);
      expect(await marker.exists(), isTrue);
    });
  });

  test('taslak kopyası yeni id ve bağımsız proje dosyaları üretir', () async {
    final Directory temporary = Directory.systemTemp.createTempSync(
      'analog_lab_duplicate_test_',
    );
    addTearDown(() async {
      if (await temporary.exists()) await temporary.delete(recursive: true);
    });
    const String sourceId = 'source-project';
    final Directory sourceDirectory = Directory(
      p.join(temporary.path, 'projects', sourceId),
    )..createSync(recursive: true);
    final String original = p.join(sourceDirectory.path, 'original.jpg');
    final String preview = p.join(sourceDirectory.path, 'preview.jpg');
    final String thumbnail = p.join(sourceDirectory.path, 'thumbnail.jpg');
    for (final String path in <String>[original, preview, thumbnail]) {
      File(path).writeAsBytesSync(const <int>[10, 20, 30]);
    }
    final DateTime now = DateTime(2026, 7, 27);
    await database.upsertProject(
      ProjectsCompanion.insert(
        id: sourceId,
        title: 'Kaynak',
        originalImagePath: original,
        previewImagePath: preview,
        thumbnailImagePath: thumbnail,
        originalFileName: 'source.jpg',
        imageWidth: 4000,
        imageHeight: 3000,
        recipeJson: const Value('{"brightness":0.3}'),
        createdAt: now,
        updatedAt: now,
        lastOpenedAt: now,
      ),
    );
    final Project source = (await database.findProjectById(sourceId))!;
    final ProjectRepository repository = ProjectRepository(database);
    final Project duplicate = await repository.duplicateDraft(source);

    expect(duplicate.id, isNot(source.id));
    expect(duplicate.title, 'Kaynak Kopyası');
    expect(duplicate.recipeJson, source.recipeJson);
    expect(duplicate.originalImagePath, isNot(source.originalImagePath));
    expect(await File(duplicate.originalImagePath).exists(), isTrue);
    expect(
      File(duplicate.originalImagePath).readAsBytesSync(),
      File(source.originalImagePath).readAsBytesSync(),
    );
    await repository.renameDraft(duplicate, 'Bağımsız Kopya');
    expect(
      (await database.findProjectById(duplicate.id))?.title,
      'Bağımsız Kopya',
    );
    expect(
      () => repository.renameDraft(duplicate, '   '),
      throwsA(isA<ProjectUpdateException>()),
    );
  });

  test('Drift schemaVersion v2 migration hedefidir', () {
    expect(database.schemaVersion, 2);
  });

  test('v1 veritabanı v2 alanlarına veri kaybetmeden migrate edilir', () async {
    await database.close();
    final Directory temporary = Directory.systemTemp.createTempSync(
      'analog_lab_migration_test_',
    );
    final File file = File(p.join(temporary.path, 'v1.sqlite'));
    final sqlite.Database legacy = sqlite.sqlite3.open(file.path);
    legacy.execute('''
      CREATE TABLE projects (
        id TEXT NOT NULL PRIMARY KEY,
        title TEXT NOT NULL,
        original_image_path TEXT NOT NULL,
        preview_image_path TEXT NOT NULL,
        thumbnail_image_path TEXT NOT NULL,
        original_file_name TEXT NOT NULL,
        image_width INTEGER NOT NULL,
        image_height INTEGER NOT NULL,
        recipe_json TEXT NOT NULL DEFAULT '{}',
        created_at INTEGER NOT NULL,
        updated_at INTEGER NOT NULL,
        last_opened_at INTEGER NOT NULL
      )
    ''');
    legacy.execute(
      '''
      INSERT INTO projects VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?)
      ''',
      <Object?>[
        'legacy-id',
        'Eski Taslak',
        'original.jpg',
        'preview.jpg',
        'thumbnail.jpg',
        'legacy.jpg',
        4000,
        3000,
        '{"brightness":0.25}',
        1,
        1,
        1,
      ],
    );
    legacy.execute('PRAGMA user_version = 1');
    legacy.close();

    final AppDatabase migrated = AppDatabase(NativeDatabase(file));
    final Project? migratedProject = await migrated.findProjectById(
      'legacy-id',
    );
    if (migratedProject == null) {
      fail('Eski taslak migration sırasında kayboldu.');
    }
    final Project project = migratedProject;
    final List<Preset> presets = await migrated.select(migrated.presets).get();

    expect(project.title, 'Eski Taslak');
    expect(project.recipeJson, '{"brightness":0.25}');
    expect(project.lastExportPath, isNull);
    expect(presets, isEmpty);
    await migrated.close();
    await temporary.delete(recursive: true);
  });
}
