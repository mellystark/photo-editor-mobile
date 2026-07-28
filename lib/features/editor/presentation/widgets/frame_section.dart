import 'dart:io';

import 'package:flutter/material.dart';

import '../../../../domain/models/edit_recipe.dart';
import '../../domain/photo_frame_style.dart';
import 'photo_effect_preview.dart';

class FrameSection extends StatelessWidget {
  const FrameSection({
    required this.photoPath,
    required this.recipe,
    required this.onStyleSelected,
    required this.onOpacityChanged,
    required this.onReset,
    super.key,
  });

  final String photoPath;
  final EditRecipe recipe;

  final ValueChanged<PhotoFrameStyle?> onStyleSelected;
  final ValueChanged<double> onOpacityChanged;
  final VoidCallback onReset;

  @override
  Widget build(BuildContext context) {
    final bool hasFrame = recipe.frameId != null;

    return Column(
      children: [
        SizedBox(
          height: 118,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: builtInPhotoFrameStyles.length + 1,
            separatorBuilder: (context, index) {
              return const SizedBox(width: 10);
            },
            itemBuilder: (context, index) {
              if (index == 0) {
                return _FrameStyleCard(
                  photoPath: photoPath,
                  style: null,
                  isSelected: recipe.frameId == null,
                  onTap: () {
                    onStyleSelected(null);
                  },
                );
              }

              final PhotoFrameStyle style = builtInPhotoFrameStyles[index - 1];

              return _FrameStyleCard(
                photoPath: photoPath,
                style: style,
                isSelected: recipe.frameId == style.id,
                onTap: () {
                  onStyleSelected(style);
                },
              );
            },
          ),
        ),
        if (!hasFrame)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 18),
            child: Text(
              'Fotoğrafa bir baskı çerçevesi ekle.',
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodyMedium,
            ),
          )
        else ...[
          const SizedBox(height: 8),
          Row(
            children: [
              const SizedBox(
                width: 105,
                child: Row(
                  children: [
                    Icon(Icons.opacity, size: 19),
                    SizedBox(width: 7),
                    Expanded(child: Text('Yoğunluk', maxLines: 1)),
                  ],
                ),
              ),
              Expanded(
                child: Slider(
                  value: recipe.frameOpacity.clamp(0.0, 1.0).toDouble(),
                  min: 0,
                  max: 1,
                  divisions: 100,
                  onChanged: onOpacityChanged,
                ),
              ),
              SizedBox(
                width: 48,
                child: Text(
                  '${(recipe.frameOpacity * 100).round()}',
                  textAlign: TextAlign.end,
                ),
              ),
            ],
          ),
          Align(
            alignment: Alignment.centerRight,
            child: TextButton.icon(
              onPressed: onReset,
              icon: const Icon(Icons.delete_outline, size: 18),
              label: const Text('Çerçeveyi kaldır'),
            ),
          ),
        ],
      ],
    );
  }
}

class _FrameStyleCard extends StatelessWidget {
  const _FrameStyleCard({
    required this.photoPath,
    required this.style,
    required this.isSelected,
    required this.onTap,
  });

  final String photoPath;
  final PhotoFrameStyle? style;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final Color borderColor = isSelected
        ? Theme.of(context).colorScheme.primary
        : Theme.of(context).colorScheme.outlineVariant;

    return SizedBox(
      width: 94,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(14),
        child: Column(
          children: [
            AnimatedContainer(
              duration: const Duration(milliseconds: 160),
              width: 86,
              height: 86,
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
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    Image.file(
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
                    if (style != null)
                      PhotoFrameOverlay(
                        frameId: style!.id,
                        opacity: style!.defaultOpacity,
                      ),
                    if (style == null)
                      const Align(
                        alignment: Alignment.topRight,
                        child: Padding(
                          padding: EdgeInsets.all(5),
                          child: DecoratedBox(
                            decoration: BoxDecoration(
                              color: Color(0xA6000000),
                              shape: BoxShape.circle,
                            ),
                            child: Padding(
                              padding: EdgeInsets.all(4),
                              child: Icon(
                                Icons.block,
                                size: 13,
                                color: Colors.white,
                              ),
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 6),
            Text(
              style?.name ?? 'Kapalı',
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
