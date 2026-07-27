import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../data/database/app_database.dart';
import '../../../data/repositories/project_repository.dart';
import '../../../data/services/stored_export_service.dart';
import '../../../domain/models/editor_session.dart';

class ProjectsPage extends ConsumerWidget {
  const ProjectsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AsyncValue<List<Project>> drafts = ref.watch(draftsProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Taslaklar',
          style: TextStyle(fontWeight: FontWeight.w700),
        ),
      ),
      body: SafeArea(
        child: drafts.when(
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (error, stackTrace) {
            debugPrint('Taslak listesi yüklenemedi: $error');
            debugPrintStack(stackTrace: stackTrace);

            return _ProjectsErrorView(
              message: error.toString(),
              onRetry: () {
                ref.invalidate(draftsProvider);
              },
            );
          },
          data: (projects) {
            if (projects.isEmpty) {
              return const _EmptyProjectsView();
            }

            return RefreshIndicator(
              onRefresh: () async {
                ref.invalidate(draftsProvider);

                // Provider'ın yeni değeri üretmesine fırsat ver.
                await ref.read(draftsProvider.future);
              },
              child: ListView.separated(
                padding: const EdgeInsets.all(16),
                physics: const AlwaysScrollableScrollPhysics(),
                itemCount: projects.length,
                separatorBuilder: (context, index) {
                  return const SizedBox(height: 12);
                },
                itemBuilder: (context, index) {
                  final Project project = projects[index];

                  return _ProjectCard(
                    project: project,
                    onOpen: () {
                      _openProject(context, ref, project);
                    },
                    onDelete: () {
                      _confirmAndDeleteProject(context, ref, project);
                    },
                    onRename: () => _renameProject(context, ref, project),
                    onDuplicate: () => _duplicateProject(context, ref, project),
                    onExport: () => _openProject(context, ref, project),
                    onShare: project.lastExportPath == null
                        ? null
                        : () => _shareLastExport(context, project),
                  );
                },
              ),
            );
          },
        ),
      ),
    );
  }

  Future<void> _openProject(
    BuildContext context,
    WidgetRef ref,
    Project project,
  ) async {
    try {
      final EditorSession session = await ref
          .read(projectRepositoryProvider)
          .openDraft(project);

      if (!context.mounted) {
        return;
      }

      await context.pushNamed('editor', extra: session);
    } catch (error, stackTrace) {
      debugPrint('Taslak açılamadı: $error');
      debugPrintStack(stackTrace: stackTrace);

      if (!context.mounted) {
        return;
      }

      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Taslak açılamadı: $error')));
    }
  }

  Future<void> _confirmAndDeleteProject(
    BuildContext context,
    WidgetRef ref,
    Project project,
  ) async {
    final bool confirmed =
        await showDialog<bool>(
          context: context,
          builder: (dialogContext) {
            return AlertDialog(
              title: const Text('Taslak silinsin mi?'),
              content: Text(
                '"${project.title}" taslağı ve ona ait '
                'fotoğraf dosyaları cihazdan kaldırılacak.',
              ),
              actions: [
                TextButton(
                  onPressed: () {
                    Navigator.of(dialogContext).pop(false);
                  },
                  child: const Text('Vazgeç'),
                ),
                FilledButton(
                  onPressed: () {
                    Navigator.of(dialogContext).pop(true);
                  },
                  child: const Text('Sil'),
                ),
              ],
            );
          },
        ) ??
        false;

    if (!confirmed || !context.mounted) {
      return;
    }

    try {
      await ref.read(projectRepositoryProvider).deleteDraft(project);

      if (!context.mounted) {
        return;
      }

      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('"${project.title}" silindi.')));
    } catch (error, stackTrace) {
      debugPrint('Taslak silinemedi: $error');
      debugPrintStack(stackTrace: stackTrace);

      if (!context.mounted) {
        return;
      }

      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Taslak silinemedi: $error')));
    }
  }

  Future<void> _renameProject(
    BuildContext context,
    WidgetRef ref,
    Project project,
  ) async {
    final TextEditingController input = TextEditingController(
      text: project.title,
    );
    final String? name = await showDialog<String>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Taslağı yeniden adlandır'),
        content: TextField(
          controller: input,
          autofocus: true,
          maxLength: 80,
          decoration: const InputDecoration(labelText: 'Proje adı'),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Vazgeç'),
          ),
          FilledButton(
            onPressed: () {
              if (input.text.trim().isNotEmpty) {
                Navigator.pop(dialogContext, input.text);
              }
            },
            child: const Text('Kaydet'),
          ),
        ],
      ),
    );
    input.dispose();
    if (name == null || !context.mounted) return;
    await ref.read(projectRepositoryProvider).renameDraft(project, name);
  }

  Future<void> _duplicateProject(
    BuildContext context,
    WidgetRef ref,
    Project project,
  ) async {
    try {
      await ref.read(projectRepositoryProvider).duplicateDraft(project);
      if (context.mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(const SnackBar(content: Text('Taslak kopyalandı.')));
      }
    } catch (error, stackTrace) {
      debugPrint('Taslak kopyalanamadı: $error');
      debugPrintStack(stackTrace: stackTrace);
      if (context.mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Taslak kopyalanamadı: $error')));
      }
    }
  }

  Future<void> _shareLastExport(BuildContext context, Project project) async {
    try {
      await const StoredExportService().share(
        project.lastExportPath!,
        project.lastExportFormat ?? 'JPEG',
      );
    } catch (error, stackTrace) {
      debugPrint('Son çıktı paylaşılamadı: $error');
      debugPrintStack(stackTrace: stackTrace);
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Son çıktı paylaşılamadı: $error')),
        );
      }
    }
  }
}

class _ProjectCard extends StatelessWidget {
  const _ProjectCard({
    required this.project,
    required this.onOpen,
    required this.onDelete,
    required this.onRename,
    required this.onDuplicate,
    required this.onExport,
    required this.onShare,
  });

  final Project project;
  final VoidCallback onOpen;
  final VoidCallback onDelete;
  final VoidCallback onRename;
  final VoidCallback onDuplicate;
  final VoidCallback onExport;
  final VoidCallback? onShare;

  @override
  Widget build(BuildContext context) {
    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onOpen,
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            children: [
              _ProjectThumbnail(thumbnailPath: project.thumbnailImagePath),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      project.title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 5),
                    Text(
                      '${project.imageWidth} × '
                      '${project.imageHeight}',
                      style: Theme.of(context).textTheme.bodyMedium,
                    ),
                    const SizedBox(height: 3),
                    Text(
                      'Son düzenleme: '
                      '${_formatDate(project.updatedAt)}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                    const SizedBox(height: 4),
                    Wrap(
                      spacing: 6,
                      runSpacing: 4,
                      children: [
                        if (project.recipeJson != '{}' &&
                            project.recipeJson.trim().isNotEmpty)
                          const Chip(
                            visualDensity: VisualDensity.compact,
                            label: Text('Düzenlendi'),
                          ),
                        if (project.lastExportedAt != null)
                          Chip(
                            visualDensity: VisualDensity.compact,
                            label: Text(
                              '${project.lastExportFormat ?? 'Çıktı'} • '
                              '${project.lastExportWidth ?? 0}×'
                              '${project.lastExportHeight ?? 0}',
                            ),
                          ),
                      ],
                    ),
                  ],
                ),
              ),
              PopupMenuButton<String>(
                tooltip: 'Taslak işlemleri',
                onSelected: (value) {
                  switch (value) {
                    case 'open':
                      onOpen();
                    case 'rename':
                      onRename();
                    case 'duplicate':
                      onDuplicate();
                    case 'export':
                      onExport();
                    case 'share':
                      onShare?.call();
                    case 'delete':
                      onDelete();
                  }
                },
                itemBuilder: (_) => [
                  const PopupMenuItem(value: 'open', child: Text('Aç')),
                  const PopupMenuItem(
                    value: 'rename',
                    child: Text('Yeniden Adlandır'),
                  ),
                  const PopupMenuItem(
                    value: 'duplicate',
                    child: Text('Kopyala'),
                  ),
                  const PopupMenuItem(
                    value: 'export',
                    child: Text('Dışa Aktar'),
                  ),
                  PopupMenuItem(
                    value: 'share',
                    enabled: onShare != null,
                    child: Text(
                      onShare == null
                          ? 'Paylaşmak için önce dışa aktar'
                          : 'Son Çıktıyı Paylaş',
                    ),
                  ),
                  const PopupMenuItem(value: 'delete', child: Text('Sil')),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ProjectThumbnail extends StatelessWidget {
  const _ProjectThumbnail({required this.thumbnailPath});

  final String thumbnailPath;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(12),
      child: SizedBox(
        width: 88,
        height: 88,
        child: Image.file(
          File(thumbnailPath),
          fit: BoxFit.cover,
          cacheWidth: 264,
          gaplessPlayback: true,
          errorBuilder: (context, error, stackTrace) {
            return ColoredBox(
              color: Theme.of(context).colorScheme.surfaceContainerHighest,
              child: const Center(
                child: Icon(Icons.broken_image_outlined, size: 32),
              ),
            );
          },
        ),
      ),
    );
  }
}

class _EmptyProjectsView extends StatelessWidget {
  const _EmptyProjectsView();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.photo_library_outlined,
              size: 72,
              color: Theme.of(context).colorScheme.outline,
            ),
            const SizedBox(height: 20),
            Text(
              'Henüz taslak yok',
              style: Theme.of(
                context,
              ).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 8),
            Text(
              'Galeriden bir fotoğraf seçtiğinde '
              'taslağın burada görünecek.',
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodyLarge,
            ),
            const SizedBox(height: 24),
            FilledButton.icon(
              onPressed: () {
                context.goNamed('home');
              },
              icon: const Icon(Icons.add_photo_alternate_outlined),
              label: const Text('Fotoğraf seç'),
            ),
          ],
        ),
      ),
    );
  }
}

class _ProjectsErrorView extends StatelessWidget {
  const _ProjectsErrorView({required this.message, required this.onRetry});

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.error_outline,
              size: 64,
              color: Theme.of(context).colorScheme.error,
            ),
            const SizedBox(height: 16),
            Text(
              'Taslaklar yüklenemedi',
              style: Theme.of(
                context,
              ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 8),
            Text(message, textAlign: TextAlign.center),
            const SizedBox(height: 24),
            FilledButton.icon(
              onPressed: onRetry,
              icon: const Icon(Icons.refresh),
              label: const Text('Yeniden dene'),
            ),
          ],
        ),
      ),
    );
  }
}

String _formatDate(DateTime date) {
  String twoDigits(int value) {
    return value.toString().padLeft(2, '0');
  }

  return '${twoDigits(date.day)}.'
      '${twoDigits(date.month)}.'
      '${date.year} '
      '${twoDigits(date.hour)}:'
      '${twoDigits(date.minute)}';
}
