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

  Future<void> _rename(Preset preset) async {
    String presetName = preset.name;

    final String? name = await showDialog<String>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Preset’i Yeniden Adlandır'),
          content: TextFormField(
            initialValue: preset.name,
            autofocus: true,
            maxLength: 50,
            textInputAction: TextInputAction.done,
            decoration: const InputDecoration(labelText: 'Preset adı'),
            onChanged: (value) {
              presetName = value;
            },
            onFieldSubmitted: (value) {
              final String normalized = value.trim();
              if (normalized.isNotEmpty) {
                Navigator.of(dialogContext).pop(normalized);
              }
            },
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.of(dialogContext).pop();
              },
              child: const Text('Vazgeç'),
            ),
            FilledButton(
              onPressed: () {
                final String normalized = presetName.trim();
                if (normalized.isNotEmpty) {
                  Navigator.of(dialogContext).pop(normalized);
                }
              },
              child: const Text('Kaydet'),
            ),
          ],
        );
      },
    );

    if (!mounted || name == null) {
      return;
    }

    try {
      await ref.read(presetRepositoryProvider).rename(preset, name.trim());
    } catch (error) {
      if (!mounted) {
        return;
      }

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Preset yeniden adlandırılamadı: $error')),
      );
    }
  }

  Future<void> _delete(Preset preset) async {
    final bool confirmed =
        await showDialog<bool>(
          context: context,
          builder: (dialogContext) => AlertDialog(
            title: const Text('Preset silinsin mi?'),
            content: Text('“${preset.name}” kalıcı olarak silinecek.'),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(dialogContext, false),
                child: const Text('Vazgeç'),
              ),
              FilledButton(
                onPressed: () => Navigator.pop(dialogContext, true),
                child: const Text('Sil'),
              ),
            ],
          ),
        ) ??
        false;
    if (confirmed && mounted) {
      await ref.read(presetRepositoryProvider).delete(preset);
    }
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
                              PopupMenuButton<String>(
                                tooltip: 'Preset işlemleri',
                                onSelected: (value) {
                                  switch (value) {
                                    case 'rename':
                                      _rename(preset);
                                    case 'up':
                                      ref
                                          .read(presetRepositoryProvider)
                                          .moveCustom(preset, items, -1);
                                    case 'down':
                                      ref
                                          .read(presetRepositoryProvider)
                                          .moveCustom(preset, items, 1);
                                    case 'delete':
                                      _delete(preset);
                                  }
                                },
                                itemBuilder: (_) => const [
                                  PopupMenuItem(
                                    value: 'rename',
                                    child: Text('Yeniden Adlandır'),
                                  ),
                                  PopupMenuItem(
                                    value: 'up',
                                    child: Text('Yukarı Taşı'),
                                  ),
                                  PopupMenuItem(
                                    value: 'down',
                                    child: Text('Aşağı Taşı'),
                                  ),
                                  PopupMenuItem(
                                    value: 'delete',
                                    child: Text('Sil'),
                                  ),
                                ],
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
