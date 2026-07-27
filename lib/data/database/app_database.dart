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

  @override
  Set<Column<Object>> get primaryKey => {id};
}

@DriftDatabase(tables: [Projects])
final class AppDatabase extends _$AppDatabase {
  AppDatabase(super.e);

  /// Uygulamanın normal çalışmasında kullanılacak bağlantı.
  AppDatabase.defaults() : super(driftDatabase(name: 'analog_lab'));

  @override
  int get schemaVersion => 1;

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
}
