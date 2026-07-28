import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';

part 'app_database.g.dart';

/// Kullanıcının fotoğraf düzenleme taslaklarını saklar.
class Projects extends Table {
  /// Fotoğraf içe aktarılırken üretilen UUID.
  TextColumn get id => text()();

  /// Taslak listesinde gösterilecek proje adı.
  TextColumn get title => text()();

  /// Değiştirilmeden saklanan kaynak fotoğraf.
  TextColumn get originalImagePath => text()();

  /// Editör ekranında kullanılacak küçültülmüş fotoğraf.
  TextColumn get previewImagePath => text()();

  /// Taslak listesinde kullanılacak küçük görsel.
  TextColumn get thumbnailImagePath => text()();

  /// Kullanıcının seçtiği dosyanın ilk adı.
  TextColumn get originalFileName => text()();

  /// Orijinal görüntünün yön düzeltmesi sonrası genişliği.
  IntColumn get imageWidth => integer()();

  /// Orijinal görüntünün yön düzeltmesi sonrası yüksekliği.
  IntColumn get imageHeight => integer()();

  /// Parlaklık, kontrast, preset gibi düzenleme ayarları.
  ///
  /// EditRecipe modelini oluşturduğumuzda bu alanda JSON
  /// olarak saklayacağız.
  TextColumn get recipeJson => text().withDefault(const Constant('{}'))();

  DateTimeColumn get createdAt => dateTime()();

  DateTimeColumn get updatedAt => dateTime()();

  DateTimeColumn get lastOpenedAt => dateTime()();

  TextColumn get lastExportPath => text().nullable()();
  DateTimeColumn get lastExportedAt => dateTime().nullable()();
  TextColumn get lastExportFormat => text().nullable()();
  IntColumn get lastExportWidth => integer().nullable()();
  IntColumn get lastExportHeight => integer().nullable()();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

class Presets extends Table {
  TextColumn get id => text()();
  TextColumn get name => text()();
  TextColumn get recipeJson => text()();
  TextColumn get thumbnailPath => text().nullable()();
  BoolColumn get isFavorite => boolean().withDefault(const Constant(false))();
  BoolColumn get isBuiltIn => boolean().withDefault(const Constant(false))();
  DateTimeColumn get createdAt => dateTime()();
  DateTimeColumn get updatedAt => dateTime()();
  IntColumn get sortOrder => integer().withDefault(const Constant(0))();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

@DriftDatabase(tables: [Projects, Presets])
final class AppDatabase extends _$AppDatabase {
  AppDatabase(super.e);

  /// Uygulamanın normal çalışmasında kullanılacak bağlantı.
  AppDatabase.defaults() : super(driftDatabase(name: 'analog_lab'));

  @override
  int get schemaVersion => 2;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onCreate: (Migrator migrator) => migrator.createAll(),
    onUpgrade: (Migrator migrator, int from, int to) async {
      if (from < 2) {
        await migrator.addColumn(projects, projects.lastExportPath);
        await migrator.addColumn(projects, projects.lastExportedAt);
        await migrator.addColumn(projects, projects.lastExportFormat);
        await migrator.addColumn(projects, projects.lastExportWidth);
        await migrator.addColumn(projects, projects.lastExportHeight);
        await migrator.createTable(presets);
      }
    },
  );

  /// Yeni proje ekler.
  ///
  /// Aynı ID zaten varsa mevcut kaydı günceller.
  Future<void> upsertProject(ProjectsCompanion project) async {
    await into(projects).insertOnConflictUpdate(project);
  }

  /// Projeleri son güncellenen en üstte olacak şekilde izler.
  Stream<List<Project>> watchAllProjects() {
    final query = select(projects)
      ..orderBy([(table) => OrderingTerm.desc(table.updatedAt)]);

    return query.watch();
  }

  Future<List<Project>> getAllProjects() => select(projects).get();

  /// Toplam taslak sayısını reaktif olarak döndürür.
  Stream<int> watchProjectCount() {
    final countExpression = projects.id.count();

    final query = selectOnly(projects)..addColumns([countExpression]);

    return query.watchSingle().map((row) => row.read(countExpression) ?? 0);
  }

  /// Kimliğe göre tek bir proje bulur.
  Future<Project?> findProjectById(String projectId) {
    final query = select(projects)
      ..where((table) => table.id.equals(projectId));

    return query.getSingleOrNull();
  }

  /// Taslağı veritabanından siler.
  ///
  /// Dönen değer silinen satır sayısıdır.
  Future<int> deleteProjectById(String projectId) {
    return (delete(
      projects,
    )..where((table) => table.id.equals(projectId))).go();
  }

  /// Taslağın son açılma ve güncellenme zamanını değiştirir.
  Future<int> markProjectOpened(String projectId, DateTime openedAt) {
    return (update(
      projects,
    )..where((table) => table.id.equals(projectId))).write(
      ProjectsCompanion(
        lastOpenedAt: Value(openedAt),
        updatedAt: Value(openedAt),
      ),
    );
  }

  /// Projenin düzenleme tarifini kaydeder.
  Future<int> updateProjectRecipe({
    required String projectId,
    required String recipeJson,
    required DateTime updatedAt,
  }) {
    return (update(
      projects,
    )..where((table) => table.id.equals(projectId))).write(
      ProjectsCompanion(
        recipeJson: Value(recipeJson),
        updatedAt: Value(updatedAt),
      ),
    );
  }

  Future<int> renameProject(
    String projectId,
    String title,
    DateTime updatedAt,
  ) {
    return (update(
      projects,
    )..where((table) => table.id.equals(projectId))).write(
      ProjectsCompanion(title: Value(title), updatedAt: Value(updatedAt)),
    );
  }

  Future<int> updateLastExport({
    required String projectId,
    required String path,
    required String format,
    required int width,
    required int height,
    required DateTime exportedAt,
  }) {
    return (update(
      projects,
    )..where((table) => table.id.equals(projectId))).write(
      ProjectsCompanion(
        lastExportPath: Value(path),
        lastExportedAt: Value(exportedAt),
        lastExportFormat: Value(format),
        lastExportWidth: Value(width),
        lastExportHeight: Value(height),
        updatedAt: Value(exportedAt),
      ),
    );
  }

  Stream<List<Preset>> watchPresets() {
    return (select(presets)..orderBy([
          (table) => OrderingTerm.desc(table.isFavorite),
          (table) => OrderingTerm.asc(table.sortOrder),
        ]))
        .watch();
  }

  Future<void> upsertPreset(PresetsCompanion preset) {
    return into(presets).insertOnConflictUpdate(preset);
  }

  Future<int> renamePreset(String id, String name, DateTime updatedAt) {
    return (update(
      presets,
    )..where((table) => table.id.equals(id) & table.isBuiltIn.not())).write(
      PresetsCompanion(name: Value(name), updatedAt: Value(updatedAt)),
    );
  }

  Future<int> setPresetFavorite(String id, bool favorite, DateTime updatedAt) {
    return (update(presets)..where((table) => table.id.equals(id))).write(
      PresetsCompanion(
        isFavorite: Value(favorite),
        updatedAt: Value(updatedAt),
      ),
    );
  }

  Future<int> setPresetSortOrder(String id, int sortOrder, DateTime updatedAt) {
    return (update(
      presets,
    )..where((table) => table.id.equals(id) & table.isBuiltIn.not())).write(
      PresetsCompanion(
        sortOrder: Value(sortOrder),
        updatedAt: Value(updatedAt),
      ),
    );
  }

  Future<int> deleteCustomPreset(String id) {
    return (delete(
      presets,
    )..where((table) => table.id.equals(id) & table.isBuiltIn.not())).go();
  }
}
