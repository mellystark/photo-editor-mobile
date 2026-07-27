import 'package:drift/drift.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';

import '../../domain/models/edit_recipe.dart';
import '../../domain/models/vintage_preset.dart';
import '../database/app_database.dart';
import '../database/database_provider.dart';

final presetRepositoryProvider = Provider<PresetRepository>((ref) {
  return PresetRepository(ref.watch(appDatabaseProvider));
});

final customPresetsProvider = StreamProvider<List<Preset>>((ref) {
  return ref.watch(presetRepositoryProvider).watchAll();
});

class PresetRepository {
  PresetRepository(this._database, {Uuid uuid = const Uuid()}) : _uuid = uuid;

  final AppDatabase _database;
  final Uuid _uuid;

  Stream<List<Preset>> watchAll() => _database.watchPresets();

  Future<void> ensureBuiltIns() async {
    final DateTime now = DateTime(2026);
    for (int index = 0; index < builtInVintagePresets.length; index++) {
      final VintagePreset preset = builtInVintagePresets[index];
      await _database.upsertPreset(
        PresetsCompanion.insert(
          id: 'builtin_${preset.id ?? 'original'}',
          name: preset.name,
          recipeJson: preset.applyTo(EditRecipe.initial()).toJsonString(),
          isBuiltIn: const Value(true),
          createdAt: now,
          updatedAt: now,
          sortOrder: Value(index),
        ),
      );
    }
  }

  Future<void> create({
    required String name,
    required EditRecipe source,
  }) async {
    final String normalized = name.trim();
    if (normalized.isEmpty) {
      throw ArgumentError.value(name, 'name', 'Boş olamaz');
    }
    final DateTime now = DateTime.now();
    final EditRecipe reusable = source.copyWith(
      presetId: null,
      dateEnabled: false,
      dateText: '',
      cropRatio: 'original',
      cropLeft: 0,
      cropTop: 0,
      cropRight: 1,
      cropBottom: 1,
      rotationQuarterTurns: 0,
    );
    await _database.upsertPreset(
      PresetsCompanion.insert(
        id: _uuid.v4(),
        name: normalized.length > 50 ? normalized.substring(0, 50) : normalized,
        recipeJson: reusable.toJsonString(),
        createdAt: now,
        updatedAt: now,
        sortOrder: Value(now.microsecondsSinceEpoch),
      ),
    );
  }

  Future<void> rename(Preset preset, String name) async {
    final String normalized = name.trim();
    if (normalized.isEmpty) {
      throw ArgumentError.value(name, 'name', 'Boş olamaz');
    }
    await _database.renamePreset(preset.id, normalized, DateTime.now());
  }

  Future<void> toggleFavorite(Preset preset) {
    return _database
        .setPresetFavorite(preset.id, !preset.isFavorite, DateTime.now())
        .then((_) {});
  }

  Future<void> moveCustom(
    Preset preset,
    List<Preset> visiblePresets,
    int offset,
  ) async {
    final List<Preset> custom =
        visiblePresets.where((item) => !item.isBuiltIn).toList()
          ..sort((a, b) => a.sortOrder.compareTo(b.sortOrder));
    final int currentIndex = custom.indexWhere((item) => item.id == preset.id);
    final int targetIndex = currentIndex + offset;
    if (currentIndex < 0 || targetIndex < 0 || targetIndex >= custom.length) {
      return;
    }
    final Preset target = custom[targetIndex];
    final DateTime now = DateTime.now();
    await _database.transaction(() async {
      await _database.setPresetSortOrder(preset.id, target.sortOrder, now);
      await _database.setPresetSortOrder(target.id, preset.sortOrder, now);
    });
  }

  Future<void> delete(Preset preset) async {
    if (preset.isBuiltIn) throw StateError('Yerleşik preset silinemez.');
    await _database.deleteCustomPreset(preset.id);
  }
}
