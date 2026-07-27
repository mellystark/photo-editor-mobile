import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../domain/models/edit_recipe.dart';
import '../../../domain/models/editor_session.dart';
import '../../../domain/models/vintage_preset.dart';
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
            tooltip: 'Renk ayarlarını sıfırla',
            onPressed: controller.resetColorAdjustments,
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
              photoPath: session.photo.previewPath,
              state: editorState,
              onBrightnessChanged: controller.updateBrightness,
              onContrastChanged: controller.updateContrast,
              onSaturationChanged: controller.updateSaturation,
              onWarmthChanged: controller.updateWarmth,
              onFadeChanged: controller.updateFade,
              onPresetSelected: controller.applyPreset,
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

    final Widget image = Image.file(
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

    return Center(
      child: InteractiveViewer(
        minScale: 1,
        maxScale: 4,
        child: _applyRecipeFilters(child: image, recipe: recipe),
      ),
    );
  }
}

enum _EditorSection { presets, adjustments }

class _EditorPanel extends StatefulWidget {
  const _EditorPanel({
    required this.photoPath,
    required this.state,
    required this.onBrightnessChanged,
    required this.onContrastChanged,
    required this.onSaturationChanged,
    required this.onWarmthChanged,
    required this.onFadeChanged,
    required this.onPresetSelected,
    required this.onUnavailableTool,
  });

  final String photoPath;
  final EditorState state;

  final ValueChanged<double> onBrightnessChanged;
  final ValueChanged<double> onContrastChanged;
  final ValueChanged<double> onSaturationChanged;
  final ValueChanged<double> onWarmthChanged;
  final ValueChanged<double> onFadeChanged;
  final ValueChanged<VintagePreset> onPresetSelected;
  final ValueChanged<String> onUnavailableTool;

  @override
  State<_EditorPanel> createState() => _EditorPanelState();
}

class _EditorPanelState extends State<_EditorPanel> {
  _EditorSection _activeSection = _EditorSection.adjustments;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: Theme.of(context).scaffoldBackgroundColor,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
      ),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxHeight: 430),
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 18),
          child: Column(
            children: [
              _SaveStatusRow(state: widget.state),
              const SizedBox(height: 10),
              AnimatedSwitcher(
                duration: const Duration(milliseconds: 180),
                child: KeyedSubtree(
                  key: ValueKey(_activeSection),
                  child: _activeSection == _EditorSection.presets
                      ? _PresetsSection(
                          photoPath: widget.photoPath,
                          recipe: widget.state.recipe,
                          onPresetSelected: widget.onPresetSelected,
                        )
                      : _AdjustmentsSection(
                          recipe: widget.state.recipe,
                          onBrightnessChanged: widget.onBrightnessChanged,
                          onContrastChanged: widget.onContrastChanged,
                          onSaturationChanged: widget.onSaturationChanged,
                          onWarmthChanged: widget.onWarmthChanged,
                          onFadeChanged: widget.onFadeChanged,
                        ),
                ),
              ),
              const Divider(height: 24),
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: [
                    _EditorTool(
                      icon: Icons.filter_vintage_outlined,
                      label: 'Filtreler',
                      isActive: _activeSection == _EditorSection.presets,
                      onTap: () {
                        setState(() {
                          _activeSection = _EditorSection.presets;
                        });
                      },
                    ),
                    _EditorTool(
                      icon: Icons.tune,
                      label: 'Ayarlar',
                      isActive: _activeSection == _EditorSection.adjustments,
                      onTap: () {
                        setState(() {
                          _activeSection = _EditorSection.adjustments;
                        });
                      },
                    ),
                    _EditorTool(
                      icon: Icons.grain,
                      label: 'Film',
                      onTap: () {
                        widget.onUnavailableTool('Film');
                      },
                    ),
                    _EditorTool(
                      icon: Icons.wb_sunny_outlined,
                      label: 'Işık',
                      onTap: () {
                        widget.onUnavailableTool('Işık');
                      },
                    ),
                    _EditorTool(
                      icon: Icons.calendar_today_outlined,
                      label: 'Tarih',
                      onTap: () {
                        widget.onUnavailableTool('Tarih');
                      },
                    ),
                    _EditorTool(
                      icon: Icons.crop_square_outlined,
                      label: 'Çerçeve',
                      onTap: () {
                        widget.onUnavailableTool('Çerçeve');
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

class _AdjustmentsSection extends StatelessWidget {
  const _AdjustmentsSection({
    required this.recipe,
    required this.onBrightnessChanged,
    required this.onContrastChanged,
    required this.onSaturationChanged,
    required this.onWarmthChanged,
    required this.onFadeChanged,
  });

  final EditRecipe recipe;

  final ValueChanged<double> onBrightnessChanged;
  final ValueChanged<double> onContrastChanged;
  final ValueChanged<double> onSaturationChanged;
  final ValueChanged<double> onWarmthChanged;
  final ValueChanged<double> onFadeChanged;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        _AdjustmentSlider(
          label: 'Parlaklık',
          icon: Icons.brightness_6_outlined,
          value: recipe.brightness,
          minimum: -1,
          maximum: 1,
          divisions: 200,
          showPlusSign: true,
          onChanged: onBrightnessChanged,
        ),
        _AdjustmentSlider(
          label: 'Kontrast',
          icon: Icons.contrast,
          value: recipe.contrast,
          minimum: -1,
          maximum: 1,
          divisions: 200,
          showPlusSign: true,
          onChanged: onContrastChanged,
        ),
        _AdjustmentSlider(
          label: 'Doygunluk',
          icon: Icons.palette_outlined,
          value: recipe.saturation,
          minimum: -1,
          maximum: 1,
          divisions: 200,
          showPlusSign: true,
          onChanged: onSaturationChanged,
        ),
        _AdjustmentSlider(
          label: 'Sıcaklık',
          icon: Icons.thermostat_outlined,
          value: recipe.warmth,
          minimum: -1,
          maximum: 1,
          divisions: 200,
          showPlusSign: true,
          onChanged: onWarmthChanged,
        ),
        _AdjustmentSlider(
          label: 'Fade',
          icon: Icons.blur_on_outlined,
          value: recipe.fade,
          minimum: 0,
          maximum: 1,
          divisions: 100,
          showPlusSign: false,
          onChanged: onFadeChanged,
        ),
      ],
    );
  }
}

class _PresetsSection extends StatelessWidget {
  const _PresetsSection({
    required this.photoPath,
    required this.recipe,
    required this.onPresetSelected,
  });

  final String photoPath;
  final EditRecipe recipe;
  final ValueChanged<VintagePreset> onPresetSelected;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 122,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: builtInVintagePresets.length,
        separatorBuilder: (context, index) {
          return const SizedBox(width: 10);
        },
        itemBuilder: (context, index) {
          final VintagePreset preset = builtInVintagePresets[index];

          final bool isSelected = _isPresetSelected(
            preset: preset,
            recipe: recipe,
          );

          return _PresetCard(
            photoPath: photoPath,
            preset: preset,
            isSelected: isSelected,
            onTap: () {
              onPresetSelected(preset);
            },
          );
        },
      ),
    );
  }
}

class _PresetCard extends StatelessWidget {
  const _PresetCard({
    required this.photoPath,
    required this.preset,
    required this.isSelected,
    required this.onTap,
  });

  final String photoPath;
  final VintagePreset preset;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final EditRecipe previewRecipe = preset.applyTo(EditRecipe.initial());

    final Color borderColor = isSelected
        ? Theme.of(context).colorScheme.primary
        : Theme.of(context).colorScheme.outlineVariant;

    return SizedBox(
      width: 92,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(14),
        child: Column(
          children: [
            AnimatedContainer(
              duration: const Duration(milliseconds: 160),
              width: 82,
              height: 82,
              padding: const EdgeInsets.all(3),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(14),
                border: Border.all(
                  color: borderColor,
                  width: isSelected ? 3 : 1,
                ),
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(9),
                child: _applyRecipeFilters(
                  child: Image.file(
                    File(photoPath),
                    fit: BoxFit.cover,
                    cacheWidth: 220,
                    gaplessPlayback: true,
                    errorBuilder: (context, error, stackTrace) {
                      return ColoredBox(
                        color: Theme.of(
                          context,
                        ).colorScheme.surfaceContainerHighest,
                        child: const Center(
                          child: Icon(Icons.broken_image_outlined),
                        ),
                      );
                    },
                  ),
                  recipe: previewRecipe,
                ),
              ),
            ),
            const SizedBox(height: 6),
            Text(
              preset.name,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.labelSmall?.copyWith(
                fontWeight: isSelected ? FontWeight.w700 : FontWeight.w400,
                color: isSelected
                    ? Theme.of(context).colorScheme.primary
                    : null,
              ),
            ),
          ],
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
    required this.minimum,
    required this.maximum,
    required this.divisions,
    required this.showPlusSign,
    required this.onChanged,
  });

  final String label;
  final IconData icon;
  final double value;
  final double minimum;
  final double maximum;
  final int divisions;
  final bool showPlusSign;
  final ValueChanged<double> onChanged;

  @override
  Widget build(BuildContext context) {
    final int percentage = (value * 100).round();

    final String displayedValue = showPlusSign && percentage > 0
        ? '+$percentage'
        : '$percentage';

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
            value: value.clamp(minimum, maximum).toDouble(),
            min: minimum,
            max: maximum,
            divisions: divisions,
            onChanged: onChanged,
          ),
        ),
        SizedBox(
          width: 42,
          child: Text(
            displayedValue,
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

Widget _applyRecipeFilters({
  required Widget child,
  required EditRecipe recipe,
}) {
  Widget filteredChild = child;

  // Efekt sırası sabit tutulmalıdır.
  //
  // Önizleme ve dışa aktarma motorunda aynı sıra
  // kullanılacak:
  //
  // Parlaklık → Kontrast → Doygunluk → Sıcaklık → Fade

  filteredChild = ColorFiltered(
    colorFilter: ColorFilter.matrix(_brightnessMatrix(recipe.brightness)),
    child: filteredChild,
  );

  filteredChild = ColorFiltered(
    colorFilter: ColorFilter.matrix(_contrastMatrix(recipe.contrast)),
    child: filteredChild,
  );

  filteredChild = ColorFiltered(
    colorFilter: ColorFilter.matrix(_saturationMatrix(recipe.saturation)),
    child: filteredChild,
  );

  filteredChild = ColorFiltered(
    colorFilter: ColorFilter.matrix(_warmthMatrix(recipe.warmth)),
    child: filteredChild,
  );

  filteredChild = ColorFiltered(
    colorFilter: ColorFilter.matrix(_fadeMatrix(recipe.fade)),
    child: filteredChild,
  );

  return filteredChild;
}

bool _isPresetSelected({
  required VintagePreset preset,
  required EditRecipe recipe,
}) {
  if (preset.id != null) {
    return recipe.presetId == preset.id;
  }

  // Manuel ayar yapılmış fakat presetId null olmuşsa
  // Orijinal seçeneğini yanlışlıkla seçili göstermeyelim.
  return recipe.presetId == null &&
      recipe.brightness.abs() < 0.0001 &&
      recipe.contrast.abs() < 0.0001 &&
      recipe.saturation.abs() < 0.0001 &&
      recipe.warmth.abs() < 0.0001 &&
      recipe.fade.abs() < 0.0001;
}

List<double> _brightnessMatrix(double amount) {
  final double offset = amount.clamp(-1.0, 1.0).toDouble() * 255;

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
  final double normalizedAmount = amount.clamp(-1.0, 1.0).toDouble();

  final double factor = 1 + normalizedAmount;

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
  final double normalizedAmount = amount.clamp(-1.0, 1.0).toDouble();

  final double factor = 1 + normalizedAmount;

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

List<double> _warmthMatrix(double amount) {
  final double normalizedAmount = amount.clamp(-1.0, 1.0).toDouble();

  // Pozitif değerlerde kırmızı artar, mavi azalır.
  // Negatif değerlerde ise soğuk ton etkisi oluşur.
  final double redFactor = 1 + (0.22 * normalizedAmount);

  final double greenFactor = 1 + (0.04 * normalizedAmount);

  final double blueFactor = 1 - (0.28 * normalizedAmount);

  return <double>[
    redFactor,
    0,
    0,
    0,
    0,
    0,
    greenFactor,
    0,
    0,
    0,
    0,
    0,
    blueFactor,
    0,
    0,
    0,
    0,
    0,
    1,
    0,
  ];
}

List<double> _fadeMatrix(double amount) {
  final double normalizedAmount = amount.clamp(0.0, 1.0).toDouble();

  // Siyah noktayı yukarı taşır ve ton aralığını
  // hafifçe sıkıştırarak analog solma etkisi üretir.
  final double factor = 1 - (0.28 * normalizedAmount);

  final double offset = 255 * 0.11 * normalizedAmount;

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
