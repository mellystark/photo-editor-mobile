import 'package:flutter/material.dart';

import '../../../../domain/models/edit_recipe.dart';
import '../../domain/crop_ratio_option.dart';

class CropSection extends StatelessWidget {
  const CropSection({
    required this.recipe,
    required this.isPositioning,
    required this.onRatioSelected,
    required this.onRotateLeft,
    required this.onRotateRight,
    required this.onPositioningChanged,
    required this.onReset,
    super.key,
  });

  final EditRecipe recipe;
  final bool isPositioning;

  final ValueChanged<String> onRatioSelected;
  final VoidCallback onRotateLeft;
  final VoidCallback onRotateRight;
  final ValueChanged<bool> onPositioningChanged;
  final VoidCallback onReset;

  @override
  Widget build(BuildContext context) {
    final int rotationDegrees =
        normalizeQuarterTurns(recipe.rotationQuarterTurns) * 90;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Align(
          alignment: Alignment.centerLeft,
          child: Text(
            'Kırpma oranı',
            style: Theme.of(
              context,
            ).textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700),
          ),
        ),
        const SizedBox(height: 8),
        SizedBox(
          height: 92,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: builtInCropRatios.length,
            separatorBuilder: (context, index) {
              return const SizedBox(width: 10);
            },
            itemBuilder: (context, index) {
              final CropRatioOption option = builtInCropRatios[index];

              return _CropRatioCard(
                option: option,
                isSelected: recipe.cropRatio == option.id,
                onTap: () {
                  onRatioSelected(option.id);
                },
              );
            },
          ),
        ),
        const SizedBox(height: 8),
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: Theme.of(
              context,
            ).colorScheme.surfaceContainerHighest.withValues(alpha: 0.55),
            borderRadius: BorderRadius.circular(14),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Icon(Icons.crop_free, size: 21),
              const SizedBox(width: 9),
              Expanded(
                child: Text(
                  recipe.cropRatio == 'free'
                      ? 'Köşeleri bağımsız sürükleyebilirsin. '
                            'Kırpma alanının içinden tutarak alanı taşı.'
                      : 'Köşeleri sürüklediğinde seçili oran korunur. '
                            'Kırpma alanının içinden tutarak alanı taşı.',
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 10),
        Row(
          children: [
            Expanded(
              child: OutlinedButton.icon(
                onPressed: onRotateLeft,
                icon: const Icon(Icons.rotate_left),
                label: const Text('Sola 90°'),
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: OutlinedButton.icon(
                onPressed: onRotateRight,
                icon: const Icon(Icons.rotate_right),
                label: const Text('Sağa 90°'),
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        Row(
          children: [
            Expanded(
              child: FilledButton.tonalIcon(
                onPressed: () {
                  onPositioningChanged(!isPositioning);
                },
                icon: Icon(isPositioning ? Icons.check : Icons.crop_free),
                label: Text(
                  isPositioning ? 'Kırpmayı tamamla' : 'Köşelerden kırp',
                ),
              ),
            ),
            const SizedBox(width: 8),
            IconButton(
              tooltip: 'Kırpma ve dönüşü sıfırla',
              onPressed: onReset,
              icon: const Icon(Icons.restart_alt),
            ),
          ],
        ),
        const SizedBox(height: 6),
        Text(
          'Dönüş: $rotationDegrees°',
          textAlign: TextAlign.center,
          style: Theme.of(context).textTheme.bodySmall?.copyWith(
            color: Theme.of(context).colorScheme.outline,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }
}

class _CropRatioCard extends StatelessWidget {
  const _CropRatioCard({
    required this.option,
    required this.isSelected,
    required this.onTap,
  });

  final CropRatioOption option;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final Color borderColor = isSelected
        ? Theme.of(context).colorScheme.primary
        : Theme.of(context).colorScheme.outlineVariant;

    final double? ratio = option.ratio;

    double previewWidth = 52;
    double previewHeight = 52;

    if (option.id == 'free') {
      previewWidth = 54;
      previewHeight = 42;
    } else if (option.id == 'original') {
      previewWidth = 54;
      previewHeight = 40;
    } else if (ratio != null) {
      if (ratio >= 1) {
        previewWidth = 54;
        previewHeight = 54 / ratio;
      } else {
        previewHeight = 54;
        previewWidth = 54 * ratio;
      }
    }

    return SizedBox(
      width: 82,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(14),
        child: Column(
          children: [
            AnimatedContainer(
              duration: const Duration(milliseconds: 160),
              width: 74,
              height: 62,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(14),
                border: Border.all(
                  color: borderColor,
                  width: isSelected ? 3 : 1,
                ),
              ),
              child: Center(
                child: Container(
                  width: previewWidth,
                  height: previewHeight,
                  decoration: BoxDecoration(
                    color: Theme.of(
                      context,
                    ).colorScheme.surfaceContainerHighest,
                    border: Border.all(
                      color: isSelected
                          ? Theme.of(context).colorScheme.primary
                          : Theme.of(context).colorScheme.outline,
                      width: 1.5,
                    ),
                  ),
                  child: option.id == 'free'
                      ? const Icon(Icons.crop_free, size: 20)
                      : option.id == 'original'
                      ? const Icon(
                          Icons.photo_size_select_actual_outlined,
                          size: 20,
                        )
                      : null,
                ),
              ),
            ),
            const SizedBox(height: 5),
            Text(
              option.label,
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
