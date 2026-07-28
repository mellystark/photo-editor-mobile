import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../data/services/photo_import_service.dart';
import '../../../data/services/device_settings_service.dart';
import '../../../domain/models/imported_photo.dart';
import '../../../data/repositories/project_repository.dart';
import '../../../data/repositories/preset_repository.dart';
import '../../../data/database/app_database.dart';
import '../../../domain/models/editor_session.dart';

class HomePage extends ConsumerStatefulWidget {
  const HomePage({super.key});

  @override
  ConsumerState<HomePage> createState() => _HomePageState();
}

class _HomePageState extends ConsumerState<HomePage> {
  bool _isImporting = false;

  @override
  void initState() {
    super.initState();

    // Android fotoğraf seçimi sırasında uygulamayı kapatmışsa
    // kaybolan seçimi uygulama açılışında kurtarmayı dene.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _recoverLostPhoto();
      _cleanupOrphanedFiles();
    });
  }

  Future<void> _cleanupOrphanedFiles() async {
    try {
      final Directory root = await ref
          .read(photoImportServiceProvider)
          .projectRootDirectory();
      final int removed = await ref
          .read(projectRepositoryProvider)
          .cleanupOrphans(projectRoot: root);
      if (removed > 0) {
        debugPrint('$removed kullanılmayan proje dosyası temizlendi.');
      }
    } catch (error, stackTrace) {
      debugPrint('Arka plan dosya temizliği tamamlanamadı: $error');
      debugPrintStack(stackTrace: stackTrace);
    }
  }

  Future<void> _recoverLostPhoto() async {
    if (_isImporting) {
      return;
    }

    try {
      final ImportedPhoto? photo = await ref
          .read(photoImportServiceProvider)
          .recoverLostPhoto();

      if (!mounted || photo == null) {
        return;
      }

      await ref.read(projectRepositoryProvider).createDraft(photo);

      if (!mounted) {
        return;
      }

      context.pushNamed(
        'editor',
        extra: EditorSession(photo: photo, initialRecipeJson: '{}'),
      );
    } catch (error, stackTrace) {
      debugPrint('Kayıp fotoğraf kurtarma hatası: $error');
      debugPrintStack(stackTrace: stackTrace);

      if (!mounted) {
        return;
      }

      _showMessage('Önceki fotoğraf seçimi kurtarılamadı: $error');
    }
  }

  Future<void> _pickPhotoFromGallery() async {
    await _importPhoto(
      () => ref.read(photoImportServiceProvider).pickFromGallery(),
    );
  }

  Future<void> _takePhoto() async {
    await _importPhoto(
      () => ref.read(photoImportServiceProvider).pickFromCamera(),
    );
  }

  Future<void> _openDraft(Project project) async {
    try {
      final EditorSession session = await ref
          .read(projectRepositoryProvider)
          .openDraft(project);
      if (mounted) context.pushNamed('editor', extra: session);
    } catch (error, stackTrace) {
      debugPrint('Taslak açılamadı: $error');
      debugPrintStack(stackTrace: stackTrace);
      if (mounted) await _showImportError(error.toString());
    }
  }

  Future<void> _importPhoto(
    Future<ImportedPhoto?> Function() selectPhoto,
  ) async {
    if (_isImporting) {
      return;
    }

    setState(() {
      _isImporting = true;
    });

    try {
      final ImportedPhoto? photo = await selectPhoto();

      if (!mounted || photo == null) {
        return;
      }

      await ref.read(projectRepositoryProvider).createDraft(photo);

      if (!mounted) {
        return;
      }

      final EditorSession session = EditorSession(
        photo: photo,
        initialRecipeJson: '{}',
      );

      // Editöre geçmeden önce yükleme durumunu kapat.
      setState(() {
        _isImporting = false;
      });

      debugPrint('Editöre gönderilen veri: ${session.runtimeType}');

      context.pushNamed('editor', extra: session);
    } catch (error, stackTrace) {
      debugPrint('Fotoğraf alma hatası: $error');
      debugPrintStack(stackTrace: stackTrace);

      if (!mounted) {
        return;
      }

      await _showImportError(error.toString());
    } finally {
      if (mounted && _isImporting) {
        setState(() {
          _isImporting = false;
        });
      }
    }
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(message)));
  }

  Future<void> _showImportError(String detail) async {
    await showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Fotoğraf alınamadı'),
        content: Text(
          '$detail\n\nKamera veya fotoğraf izni reddedildiyse uygulama '
          'ayarlarından izin verebilirsiniz.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Kapat'),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(dialogContext);
              _pickPhotoFromGallery();
            },
            child: const Text('Tekrar Dene'),
          ),
          FilledButton(
            onPressed: () {
              Navigator.pop(dialogContext);
              const DeviceSettingsService().openAppSettings();
            },
            child: const Text('Ayarlar'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final AsyncValue<int> draftCount = ref.watch(draftCountProvider);
    final AsyncValue<List<Project>> drafts = ref.watch(draftsProvider);
    final AsyncValue<List<Preset>> presets = ref.watch(customPresetsProvider);
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Analog Lab',
          style: TextStyle(fontWeight: FontWeight.w700),
        ),
        actions: [
          IconButton(
            tooltip: 'Ayarlar',
            onPressed: () => context.pushNamed('settings'),
            icon: const Icon(Icons.settings_outlined),
          ),
        ],
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            Text(
              'Fotoğraflarına analog bir dokunuş kat.',
              style: Theme.of(
                context,
              ).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 8),
            Text(
              'Fotoğraf seç, vintage efektlerini uygula ve kendi stilini oluştur.',
              style: Theme.of(context).textTheme.bodyLarge,
            ),
            const SizedBox(height: 20),

            if (_isImporting) ...[
              const LinearProgressIndicator(),
              const SizedBox(height: 8),
              Text(
                'Fotoğraf hazırlanıyor...',
                style: Theme.of(context).textTheme.bodyMedium,
              ),
              const SizedBox(height: 20),
            ],

            _ActionCard(
              icon: Icons.photo_library_outlined,
              title: 'Galeriden fotoğraf seç',
              description: 'Cihazındaki bir fotoğrafı düzenlemeye başla.',
              onTap: _isImporting ? null : _pickPhotoFromGallery,
            ),
            const SizedBox(height: 12),

            _ActionCard(
              icon: Icons.camera_alt_outlined,
              title: 'Kamerayla çek',
              description: 'Yeni bir fotoğraf çekip doğrudan düzenle.',
              onTap: _isImporting ? null : _takePhoto,
            ),
            const SizedBox(height: 28),

            Text(
              'Kütüphanem',
              style: Theme.of(
                context,
              ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 12),

            Row(
              children: [
                Expanded(
                  child: _LibraryCard(
                    icon: Icons.edit_note_outlined,
                    title: 'Taslaklar',
                    value: draftCount.when(
                      data: (count) => count.toString(),
                      loading: () => '…',
                      error: (error, stackTrace) {
                        debugPrint('Taslak sayısı alınamadı: $error');
                        return '!';
                      },
                    ),
                    onTap: () {
                      context.pushNamed('projects');
                    },
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _LibraryCard(
                    icon: Icons.auto_awesome_outlined,
                    title: 'Presetler',
                    value: presets.when(
                      data: (items) => items
                          .where((item) => !item.isBuiltIn)
                          .length
                          .toString(),
                      loading: () => '…',
                      error: (_, _) => '!',
                    ),
                    onTap: () {
                      context.pushNamed('presets');
                    },
                  ),
                ),
              ],
            ),
            const SizedBox(height: 28),
            Row(
              children: [
                Expanded(
                  child: Text(
                    'Son Taslaklar',
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                TextButton(
                  onPressed: () => context.pushNamed('projects'),
                  child: const Text('Tümünü Gör'),
                ),
              ],
            ),
            const SizedBox(height: 8),
            drafts.when(
              loading: () => const Padding(
                padding: EdgeInsets.symmetric(vertical: 24),
                child: Center(child: CircularProgressIndicator()),
              ),
              error: (error, _) => Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    children: [
                      const Text('Taslaklar yüklenemedi.'),
                      const SizedBox(height: 8),
                      OutlinedButton.icon(
                        onPressed: () => ref.invalidate(draftsProvider),
                        icon: const Icon(Icons.refresh),
                        label: const Text('Tekrar Dene'),
                      ),
                    ],
                  ),
                ),
              ),
              data: (items) {
                if (items.isEmpty) {
                  return Card(
                    child: Padding(
                      padding: const EdgeInsets.all(20),
                      child: Column(
                        children: [
                          const Icon(Icons.photo_outlined, size: 42),
                          const SizedBox(height: 12),
                          Text(
                            'Henüz bir analog anın yok.',
                            style: Theme.of(context).textTheme.titleMedium,
                          ),
                          const SizedBox(height: 6),
                          const Text(
                            'Bir fotoğraf seçerek ilk düzenlemeni oluştur.',
                            textAlign: TextAlign.center,
                          ),
                        ],
                      ),
                    ),
                  );
                }
                return Column(
                  children: [
                    for (final Project project in items.take(3))
                      Card(
                        child: ListTile(
                          minTileHeight: 72,
                          leading: ClipRRect(
                            borderRadius: BorderRadius.circular(8),
                            child: Image.file(
                              File(project.thumbnailImagePath),
                              width: 52,
                              height: 52,
                              cacheWidth: 156,
                              fit: BoxFit.cover,
                              errorBuilder: (_, _, _) => const SizedBox(
                                width: 52,
                                height: 52,
                                child: Icon(Icons.broken_image_outlined),
                              ),
                            ),
                          ),
                          title: Text(
                            project.title,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          subtitle: Text(
                            project.lastExportedAt == null
                                ? 'Taslak'
                                : 'Son çıktı mevcut',
                          ),
                          trailing: const Icon(Icons.chevron_right),
                          onTap: () => _openDraft(project),
                        ),
                      ),
                  ],
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}

class _ActionCard extends StatelessWidget {
  const _ActionCard({
    required this.icon,
    required this.title,
    required this.description,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final String description;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(18),
          child: Row(
            children: [
              Container(
                width: 52,
                height: 52,
                decoration: BoxDecoration(
                  color: Theme.of(context).colorScheme.primaryContainer,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Icon(
                  icon,
                  color: Theme.of(context).colorScheme.onPrimaryContainer,
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      description,
                      style: Theme.of(context).textTheme.bodyMedium,
                    ),
                  ],
                ),
              ),
              const Icon(Icons.chevron_right),
            ],
          ),
        ),
      ),
    );
  }
}

class _LibraryCard extends StatelessWidget {
  const _LibraryCard({
    required this.icon,
    required this.title,
    required this.value,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final String value;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(18),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(icon),
              const SizedBox(height: 20),
              Text(
                value,
                style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 2),
              Row(
                children: [
                  Expanded(
                    child: Text(
                      title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  const Icon(Icons.chevron_right, size: 20),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
