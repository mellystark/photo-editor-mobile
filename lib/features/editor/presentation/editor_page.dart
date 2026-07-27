import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../domain/models/edit_recipe.dart';
import '../../../domain/models/editor_session.dart';
import '../application/editor_controller.dart';
import '../application/editor_state.dart';

class EditorPage extends ConsumerWidget {
  const EditorPage({required this.session, super.key});

  final EditorSession session;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final provider = editorControllerProvider(session);

    final EditorState editorState = ref.watch(provider);

    final EditorController controller = ref.read(provider.notifier);

    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.black,
        foregroundColor: Colors.white,
        title: const Text(
          'Düzenle',
          style: TextStyle(fontWeight: FontWeight.w700),
        ),
        actions: [
          IconButton(
            tooltip: 'Temel ayarları sıfırla',
            onPressed: controller.resetBasicAdjustments,
            icon: const Icon(Icons.restart_alt),
          ),
          IconButton(
            tooltip: 'Taslağı kaydet',
            onPressed: editorState.isSaving
                ? null
                : () async {
                    await controller.saveNow();

                    if (!context.mounted) {
                      return;
                    }

                    final EditorState savedState = ref.read(provider);

                    final String message = savedState.saveError == null
                        ? 'Taslak kaydedildi.'
                        : 'Taslak kaydedilemedi: '
                              '${savedState.saveError}';

                    ScaffoldMessenger.of(
                      context,
                    ).showSnackBar(SnackBar(content: Text(message)));
                  },
            icon: editorState.isSaving
                ? const SizedBox(
                    width: 22,
                    height: 22,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: Colors.white,
                    ),
                  )
                : const Icon(Icons.save_outlined),
          ),
        ],
      ),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: _FilteredPhotoPreview(
                photoPath: session.photo.previewPath,
                recipe: editorState.recipe,
              ),
            ),
            _EditorPanel(
              state: editorState,
              onBrightnessChanged: controller.updateBrightness,
              onContrastChanged: controller.updateContrast,
              onSaturationChanged: controller.updateSaturation,
              onUnavailableTool: (toolName) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(
                      '$toolName özelliğini sonraki '
                      'aşamada ekleyeceğiz.',
                    ),
                  ),
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}

class _FilteredPhotoPreview extends StatelessWidget {
  const _FilteredPhotoPreview({required this.photoPath, required this.recipe});

  final String photoPath;
  final EditRecipe recipe;

  @override
  Widget build(BuildContext context) {
    final File imageFile = File(photoPath);

    final int cacheWidth =
        (MediaQuery.sizeOf(context).width *
                MediaQuery.devicePixelRatioOf(context))
            .round()
            .clamp(800, 2000);

    Widget image = Image.file(
      imageFile,
      cacheWidth: cacheWidth,
      fit: BoxFit.contain,
      gaplessPlayback: true,
      errorBuilder: (context, error, stackTrace) {
        return const Padding(
          padding: EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.broken_image_outlined, color: Colors.white, size: 52),
              SizedBox(height: 12),
              Text(
                'Fotoğraf görüntülenemedi.',
                style: TextStyle(color: Colors.white),
              ),
            ],
          ),
        );
      },
    );

    // Uygulama sırası:
    // Parlaklık → Kontrast → Doygunluk
    image = ColorFiltered(
      colorFilter: ColorFilter.matrix(_brightnessMatrix(recipe.brightness)),
      child: image,
    );

    image = ColorFiltered(
      colorFilter: ColorFilter.matrix(_contrastMatrix(recipe.contrast)),
      child: image,
    );

    image = ColorFiltered(
      colorFilter: ColorFilter.matrix(_saturationMatrix(recipe.saturation)),
      child: image,
    );

    return Center(
      child: InteractiveViewer(minScale: 1, maxScale: 4, child: image),
    );
  }
}

class _EditorPanel extends StatelessWidget {
  const _EditorPanel({
    required this.state,
    required this.onBrightnessChanged,
    required this.onContrastChanged,
    required this.onSaturationChanged,
    required this.onUnavailableTool,
  });

  final EditorState state;

  final ValueChanged<double> onBrightnessChanged;
  final ValueChanged<double> onContrastChanged;
  final ValueChanged<double> onSaturationChanged;
  final ValueChanged<String> onUnavailableTool;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: Theme.of(context).scaffoldBackgroundColor,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
      ),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxHeight: 340),
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 18),
          child: Column(
            children: [
              _SaveStatusRow(state: state),
              const SizedBox(height: 8),
              _AdjustmentSlider(
                label: 'Parlaklık',
                icon: Icons.brightness_6_outlined,
                value: state.recipe.brightness,
                onChanged: onBrightnessChanged,
              ),
              _AdjustmentSlider(
                label: 'Kontrast',
                icon: Icons.contrast,
                value: state.recipe.contrast,
                onChanged: onContrastChanged,
              ),
              _AdjustmentSlider(
                label: 'Doygunluk',
                icon: Icons.palette_outlined,
                value: state.recipe.saturation,
                onChanged: onSaturationChanged,
              ),
              const Divider(height: 24),
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: [
                    _EditorTool(
                      icon: Icons.filter_vintage_outlined,
                      label: 'Filtreler',
                      onTap: () {
                        onUnavailableTool('Filtreler');
                      },
                    ),
                    _EditorTool(
                      icon: Icons.tune,
                      label: 'Ayarlar',
                      isActive: true,
                      onTap: () {},
                    ),
                    _EditorTool(
                      icon: Icons.grain,
                      label: 'Film',
                      onTap: () {
                        onUnavailableTool('Film');
                      },
                    ),
                    _EditorTool(
                      icon: Icons.wb_sunny_outlined,
                      label: 'Işık',
                      onTap: () {
                        onUnavailableTool('Işık');
                      },
                    ),
                    _EditorTool(
                      icon: Icons.calendar_today_outlined,
                      label: 'Tarih',
                      onTap: () {
                        onUnavailableTool('Tarih');
                      },
                    ),
                    _EditorTool(
                      icon: Icons.crop_square_outlined,
                      label: 'Çerçeve',
                      onTap: () {
                        onUnavailableTool('Çerçeve');
                      },
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SaveStatusRow extends StatelessWidget {
  const _SaveStatusRow({required this.state});

  final EditorState state;

  @override
  Widget build(BuildContext context) {
    late final IconData icon;
    late final String text;
    late final Color color;

    if (state.saveError != null) {
      icon = Icons.error_outline;
      text = 'Kaydedilemedi';
      color = Theme.of(context).colorScheme.error;
    } else if (state.isSaving) {
      icon = Icons.sync;
      text = 'Kaydediliyor...';
      color = Theme.of(context).colorScheme.primary;
    } else if (state.hasUnsavedChanges) {
      icon = Icons.schedule;
      text = 'Değişiklikler bekliyor';
      color = Theme.of(context).colorScheme.secondary;
    } else if (state.lastSavedAt != null) {
      icon = Icons.cloud_done_outlined;
      text = 'Taslak kaydedildi';
      color = Theme.of(context).colorScheme.primary;
    } else {
      icon = Icons.check_circle_outline;
      text = 'Taslak güncel';
      color = Theme.of(context).colorScheme.outline;
    }

    return Row(
      children: [
        Icon(icon, size: 18, color: color),
        const SizedBox(width: 7),
        Expanded(
          child: Text(
            text,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
              color: color,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ],
    );
  }
}

class _AdjustmentSlider extends StatelessWidget {
  const _AdjustmentSlider({
    required this.label,
    required this.icon,
    required this.value,
    required this.onChanged,
  });

  final String label;
  final IconData icon;
  final double value;
  final ValueChanged<double> onChanged;

  @override
  Widget build(BuildContext context) {
    final int percentage = (value * 100).round();

    return Row(
      children: [
        SizedBox(
          width: 105,
          child: Row(
            children: [
              Icon(icon, size: 19),
              const SizedBox(width: 7),
              Expanded(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
        ),
        Expanded(
          child: Slider(
            value: value.clamp(-1.0, 1.0),
            min: -1,
            max: 1,
            divisions: 200,
            onChanged: onChanged,
          ),
        ),
        SizedBox(
          width: 42,
          child: Text(
            percentage > 0 ? '+$percentage' : '$percentage',
            textAlign: TextAlign.end,
            style: Theme.of(context).textTheme.labelMedium?.copyWith(
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
        ),
      ],
    );
  }
}

class _EditorTool extends StatelessWidget {
  const _EditorTool({
    required this.icon,
    required this.label,
    required this.onTap,
    this.isActive = false,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final bool isActive;

  @override
  Widget build(BuildContext context) {
    final Color foregroundColor = isActive
        ? Theme.of(context).colorScheme.onPrimaryContainer
        : Theme.of(context).colorScheme.onSurface;

    final Color backgroundColor = isActive
        ? Theme.of(context).colorScheme.primaryContainer
        : Colors.transparent;

    return SizedBox(
      width: 76,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(14),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 4),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 42,
                height: 42,
                decoration: BoxDecoration(
                  color: backgroundColor,
                  borderRadius: BorderRadius.circular(13),
                ),
                child: Icon(icon, color: foregroundColor),
              ),
              const SizedBox(height: 5),
              Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: Theme.of(context).textTheme.labelSmall?.copyWith(
                  color: foregroundColor,
                  fontWeight: isActive ? FontWeight.w700 : FontWeight.w400,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

List<double> _brightnessMatrix(double amount) {
  final double offset = amount.clamp(-1.0, 1.0) * 255;

  return <double>[
    1,
    0,
    0,
    0,
    offset,
    0,
    1,
    0,
    0,
    offset,
    0,
    0,
    1,
    0,
    offset,
    0,
    0,
    0,
    1,
    0,
  ];
}

List<double> _contrastMatrix(double amount) {
  final double factor = 1 + amount.clamp(-1.0, 1.0);

  final double offset = 128 * (1 - factor);

  return <double>[
    factor,
    0,
    0,
    0,
    offset,
    0,
    factor,
    0,
    0,
    offset,
    0,
    0,
    factor,
    0,
    offset,
    0,
    0,
    0,
    1,
    0,
  ];
}

List<double> _saturationMatrix(double amount) {
  final double factor = 1 + amount.clamp(-1.0, 1.0);

  const double redWeight = 0.2126;
  const double greenWeight = 0.7152;
  const double blueWeight = 0.0722;

  final double inverse = 1 - factor;

  return <double>[
    redWeight * inverse + factor,
    greenWeight * inverse,
    blueWeight * inverse,
    0,
    0,
    redWeight * inverse,
    greenWeight * inverse + factor,
    blueWeight * inverse,
    0,
    0,
    redWeight * inverse,
    greenWeight * inverse,
    blueWeight * inverse + factor,
    0,
    0,
    0,
    0,
    0,
    1,
    0,
  ];
}
