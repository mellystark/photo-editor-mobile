import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:drift/drift.dart';
import 'package:path/path.dart' as p;
import 'package:uuid/uuid.dart';

import '../../domain/models/imported_photo.dart';
import '../database/app_database.dart';
import '../database/database_provider.dart';
import '../../domain/models/editor_session.dart';

final projectRepositoryProvider = Provider<ProjectRepository>((ref) {
  final database = ref.watch(appDatabaseProvider);

  return ProjectRepository(database);
});

/// Ana ekrandaki taslak sayısını reaktif olarak sağlar.
final draftCountProvider = StreamProvider<int>((ref) {
  final repository = ref.watch(projectRepositoryProvider);

  return repository.watchDraftCount();
});

/// Taslaklar ekranındaki proje listesini reaktif olarak sağlar.
final draftsProvider = StreamProvider<List<Project>>((ref) {
  final repository = ref.watch(projectRepositoryProvider);

  return repository.watchDrafts();
});

class ProjectRepository {
  ProjectRepository(this._database, {Uuid uuid = const Uuid()}) : _uuid = uuid;

  final AppDatabase _database;
  final Uuid _uuid;

  /// İçe aktarılan fotoğraftan yeni bir taslak oluşturur.
  Future<void> createDraft(ImportedPhoto photo) async {
    final String rawTitle = p
        .basenameWithoutExtension(photo.originalFileName)
        .trim();

    final String title = rawTitle.isEmpty ? 'İsimsiz Taslak' : rawTitle;

    await _database.upsertProject(
      ProjectsCompanion.insert(
        id: photo.projectId,
        title: title,
        originalImagePath: photo.originalPath,
        previewImagePath: photo.previewPath,
        thumbnailImagePath: photo.thumbnailPath,
        originalFileName: photo.originalFileName,
        imageWidth: photo.width,
        imageHeight: photo.height,
        createdAt: photo.importedAt,
        updatedAt: photo.importedAt,
        lastOpenedAt: photo.importedAt,
      ),
    );
  }

  /// Ana ekranda gösterilecek taslak sayısını izler.
  Stream<int> watchDraftCount() {
    return _database.watchAllProjects().map((projects) => projects.length);
  }

  /// Bütün taslakları son güncellenen en üstte olacak biçimde izler.
  Stream<List<Project>> watchDrafts() {
    return _database.watchAllProjects();
  }

  /// Tek bir taslağı kimliğine göre bulur.
  Future<Project?> findDraft(String projectId) {
    return _database.findProjectById(projectId);
  }

  /// Veritabanı kaydını editörün kullandığı modele dönüştürür.
  ///
  /// Önizleme dosyası bulunamazsa orijinal fotoğrafı kullanır.

  /// Veritabanındaki taslağı yeniden editör oturumuna dönüştürür.
  Future<EditorSession> openDraft(Project project) async {
    final File originalFile = File(project.originalImagePath);

    if (!await originalFile.exists()) {
      throw const ProjectFileException(
        'Taslağın kaynak fotoğrafı cihazda bulunamadı.',
      );
    }

    final File previewFile = File(project.previewImagePath);

    final String usablePreviewPath = await previewFile.exists()
        ? previewFile.path
        : originalFile.path;

    final DateTime openedAt = DateTime.now();

    await _database.markProjectOpened(project.id, openedAt);

    final ImportedPhoto photo = ImportedPhoto(
      projectId: project.id,
      originalPath: originalFile.path,
      previewPath: usablePreviewPath,
      thumbnailPath: project.thumbnailImagePath,
      originalFileName: project.originalFileName,
      width: project.imageWidth,
      height: project.imageHeight,
      importedAt: project.createdAt,
    );

    return EditorSession(photo: photo, initialRecipeJson: project.recipeJson);
  }

  /// Editörde değiştirilen ayarları veritabanına kaydeder.
  Future<void> saveRecipe({
    required String projectId,
    required String recipeJson,
  }) async {
    final int updatedRows = await _database.updateProjectRecipe(
      projectId: projectId,
      recipeJson: recipeJson,
      updatedAt: DateTime.now(),
    );

    if (updatedRows == 0) {
      throw const ProjectUpdateException(
        'Düzenlenecek taslak veritabanında bulunamadı.',
      );
    }
  }

  Future<void> renameDraft(Project project, String requestedTitle) async {
    final String title = requestedTitle.trim();
    if (title.isEmpty) {
      throw const ProjectUpdateException('Proje adı boş bırakılamaz.');
    }
    final int changed = await _database.renameProject(
      project.id,
      title.length > 80 ? title.substring(0, 80) : title,
      DateTime.now(),
    );
    if (changed != 1) {
      throw const ProjectUpdateException('Taslak yeniden adlandırılamadı.');
    }
  }

  Future<void> recordExport({
    required String projectId,
    required String path,
    required String format,
    required int width,
    required int height,
  }) async {
    await _database.updateLastExport(
      projectId: projectId,
      path: path,
      format: format,
      width: width,
      height: height,
      exportedAt: DateTime.now(),
    );
  }

  Future<Project> duplicateDraft(Project project) async {
    final String newId = _uuid.v4();
    final Directory sourceDirectory = File(project.originalImagePath).parent;
    if (!await sourceDirectory.exists()) {
      throw const ProjectFileException(
        'Kopyalanacak proje dosyaları bulunamadı.',
      );
    }
    final Directory destination = Directory(
      p.join(sourceDirectory.parent.path, newId),
    );
    await destination.create(recursive: true);
    try {
      Future<String> copyPath(String sourcePath) async {
        final File source = File(sourcePath);
        if (!await source.exists()) {
          throw ProjectFileException(
            'Proje dosyası bulunamadı: ${p.basename(sourcePath)}',
          );
        }
        return (await source.copy(
          p.join(destination.path, p.basename(sourcePath)),
        )).path;
      }

      final String original = await copyPath(project.originalImagePath);
      final String preview = await copyPath(project.previewImagePath);
      final String thumbnail = await copyPath(project.thumbnailImagePath);
      final DateTime now = DateTime.now();
      await _database.upsertProject(
        ProjectsCompanion.insert(
          id: newId,
          title: '${project.title} Kopyası',
          originalImagePath: original,
          previewImagePath: preview,
          thumbnailImagePath: thumbnail,
          originalFileName: project.originalFileName,
          imageWidth: project.imageWidth,
          imageHeight: project.imageHeight,
          recipeJson: Value(project.recipeJson),
          createdAt: now,
          updatedAt: now,
          lastOpenedAt: now,
        ),
      );
      return (await _database.findProjectById(newId))!;
    } catch (_) {
      if (await destination.exists()) {
        await destination.delete(recursive: true);
      }
      rethrow;
    }
  }

  Future<int> cleanupOrphans({
    Duration minimumAge = const Duration(hours: 24),
    Directory? projectRoot,
  }) async {
    final List<Project> projects = await _database.getAllProjects();
    final Directory? inferredRoot = projects.isEmpty
        ? null
        : File(projects.first.originalImagePath).parent.parent;
    final Directory? root = projectRoot ?? inferredRoot;
    if (root == null) return 0;
    if (!await root.exists() || p.basename(root.path) != 'projects') return 0;
    final Set<String> liveIds = projects.map((project) => project.id).toSet();
    final DateTime threshold = DateTime.now().subtract(minimumAge);
    int removed = 0;
    await for (final FileSystemEntity entity in root.list()) {
      final FileStat stat = await entity.stat();
      if (stat.modified.isAfter(threshold)) continue;
      if (entity is Directory && !liveIds.contains(p.basename(entity.path))) {
        await entity.delete(recursive: true);
        removed++;
      } else if (entity is File && entity.path.endsWith('.tmp')) {
        await entity.delete();
        removed++;
      }
    }
    return removed;
  }

  /// Taslağın veritabanı kaydını ve proje klasörünü siler.
  Future<void> deleteDraft(Project project) async {
    final int deletedRowCount = await _database.deleteProjectById(project.id);

    if (deletedRowCount == 0) {
      throw const ProjectDeleteException(
        'Silinecek taslak veritabanında bulunamadı.',
      );
    }

    final Directory projectDirectory = File(project.originalImagePath).parent;

    // Yanlış bir yolu yanlışlıkla silmemek için klasör adının
    // proje UUID'siyle eşleşmesini kontrol ediyoruz.
    if (p.basename(projectDirectory.path) != project.id) {
      debugPrint(
        'Proje klasörü silinmedi. Beklenmeyen yol: '
        '${projectDirectory.path}',
      );
      return;
    }

    try {
      if (await projectDirectory.exists()) {
        await projectDirectory.delete(recursive: true);
      }
    } catch (error, stackTrace) {
      // Veritabanı kaydı silinmiştir. Dosya temizliği başarısız
      // olursa uygulamayı çökertmek yerine hatayı kayda geçiriyoruz.
      debugPrint('Proje klasörü temizlenemedi: $error');
      debugPrintStack(stackTrace: stackTrace);
    }
  }
}

class ProjectFileException implements Exception {
  const ProjectFileException(this.message);

  final String message;

  @override
  String toString() => message;
}

class ProjectDeleteException implements Exception {
  const ProjectDeleteException(this.message);

  final String message;

  @override
  String toString() => message;
}

class ProjectUpdateException implements Exception {
  const ProjectUpdateException(this.message);

  final String message;

  @override
  String toString() => message;
}
