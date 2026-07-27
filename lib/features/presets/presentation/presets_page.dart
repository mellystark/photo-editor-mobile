import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../data/database/app_database.dart';
import '../../../data/repositories/preset_repository.dart';

class PresetsPage extends ConsumerStatefulWidget {
  const PresetsPage({super.key});

  @override
  ConsumerState<PresetsPage> createState() => _PresetsPageState();
}

class _PresetsPageState extends ConsumerState<PresetsPage> {
  @override
  void initState() {
    super.initState();
    Future.microtask(() => ref.read(presetRepositoryProvider).ensureBuiltIns());
  }

  @override
  Widget build(BuildContext context) {
    final AsyncValue<List<Preset>> presets = ref.watch(customPresetsProvider);
    return Scaffold(
      appBar: AppBar(title: const Text('Presetler')),
      body: SafeArea(
        child: presets.when(
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (error, _) =>
              Center(child: Text('Presetler yüklenemedi: $error')),
          data: (items) => items.isEmpty
              ? const Center(child: Text('Henüz preset yok.'))
              : ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: items.length,
                  itemBuilder: (_, index) {
                    final Preset preset = items[index];
                    return Card(
                      child: ListTile(
                        leading: Icon(
                          preset.isBuiltIn
                              ? Icons.filter_vintage
                              : Icons.person_outline,
                        ),
                        title: Text(preset.name),
                        subtitle: Text(
                          preset.isBuiltIn ? 'Analog Lab' : 'Benim Presetim',
                        ),
                        trailing: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            IconButton(
                              tooltip: preset.isFavorite
                                  ? 'Favoriden çıkar'
                                  : 'Favoriye ekle',
                              onPressed: () => ref
                                  .read(presetRepositoryProvider)
                                  .toggleFavorite(preset),
                              icon: Icon(
                                preset.isFavorite
                                    ? Icons.favorite
                                    : Icons.favorite_border,
                              ),
                            ),
                            if (!preset.isBuiltIn)
                              IconButton(
                                tooltip: 'Preset’i sil',
                                onPressed: () => ref
                                    .read(presetRepositoryProvider)
                                    .delete(preset),
                                icon: const Icon(Icons.delete_outline),
                              ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
        ),
      ),
    );
  }
}
