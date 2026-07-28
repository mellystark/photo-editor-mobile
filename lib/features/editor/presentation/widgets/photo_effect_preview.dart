import 'dart:io';
import 'dart:math' as math;
import 'dart:ui' show BlurStyle, MaskFilter, PointMode;

import 'package:flutter/material.dart';

import '../../../../domain/models/edit_recipe.dart';
import '../../domain/crop_ratio_option.dart';
import '../../domain/date_stamp_style.dart';
import '../../domain/light_leak_style.dart';
import '../../domain/photo_frame_style.dart';
import '../../domain/effect_render_spec.dart';
import '../../domain/procedural_effect_style.dart';

class PhotoEffectPreview extends StatelessWidget {
  const PhotoEffectPreview({
    required this.photoPath,
    required this.imageWidth,
    required this.imageHeight,
    required this.recipe,
    required this.grainSeed,
    required this.lightPositioningEnabled,
    required this.datePositioningEnabled,
    required this.cropPositioningEnabled,
    required this.proceduralPositioningKind,
    required this.onLightPositionChanged,
    required this.onDatePositionChanged,
    required this.onCropRectChanged,
    required this.onProceduralPositionChanged,
    super.key,
  });

  final String photoPath;
  final int imageWidth;
  final int imageHeight;
  final EditRecipe recipe;
  final int grainSeed;

  final bool lightPositioningEnabled;
  final bool datePositioningEnabled;
  final bool cropPositioningEnabled;
  final ProceduralEffectKind? proceduralPositioningKind;

  final ValueChanged<Offset> onLightPositionChanged;

  final ValueChanged<Offset> onDatePositionChanged;

  final ValueChanged<Rect> onCropRectChanged;
  final ValueChanged<Offset> onProceduralPositionChanged;

  @override
  Widget build(BuildContext context) {
    final double imageAspectRatio = resolveRotatedImageAspectRatio(
      imageWidth: imageWidth,
      imageHeight: imageHeight,
      rotationQuarterTurns: recipe.rotationQuarterTurns,
    );

    final Rect cropRect = sanitizeNormalizedCropRect(
      Rect.fromLTRB(
        recipe.cropLeft,
        recipe.cropTop,
        recipe.cropRight,
        recipe.cropBottom,
      ),
    );

    if (cropPositioningEnabled) {
      return _RealCropEditor(
        photoPath: photoPath,
        imageWidth: imageWidth,
        imageHeight: imageHeight,
        recipe: recipe,
        grainSeed: grainSeed,
        imageAspectRatio: imageAspectRatio,
        cropRect: cropRect,
        lockedAspectRatio: resolveLockedCropAspectRatio(
          cropRatio: recipe.cropRatio,
          imageAspectRatio: imageAspectRatio,
        ),
        onCropRectChanged: onCropRectChanged,
      );
    }

    final double outputAspectRatio = resolveCropRectAspectRatio(
      cropRect: cropRect,
      imageAspectRatio: imageAspectRatio,
    );

    return LayoutBuilder(
      builder: (context, constraints) {
        if (constraints.maxWidth <= 0 || constraints.maxHeight <= 0) {
          return const SizedBox.shrink();
        }

        final Rect outputRect = _fitRectForAspect(
          bounds: Size(constraints.maxWidth, constraints.maxHeight),
          aspectRatio: outputAspectRatio,
        );

        final double density = MediaQuery.devicePixelRatioOf(context);

        final int cacheWidth =
            (math.max(outputRect.width, outputRect.height) *
                    density /
                    math.max(0.08, cropRect.width))
                .round()
                .clamp(800, 4000)
                .toInt();

        final Widget editedPhoto = PhotoEffectLayer(
          recipe: recipe,
          grainSeed: grainSeed,
          child: _CroppedOutputImage(
            photoPath: photoPath,
            imageWidth: imageWidth,
            imageHeight: imageHeight,
            cacheWidth: cacheWidth,
            cropRect: cropRect,
            rotationQuarterTurns: recipe.rotationQuarterTurns,
          ),
        );

        Widget preview = editedPhoto;

        final bool overlayPositioning =
            lightPositioningEnabled ||
            datePositioningEnabled ||
            proceduralPositioningKind != null;

        if (!overlayPositioning) {
          preview = InteractiveViewer(
            minScale: 1,
            maxScale: 4,
            child: SizedBox.expand(child: editedPhoto),
          );
        } else {
          final String message = datePositioningEnabled
              ? 'Tarihi taşımak için dokun veya sürükle'
              : proceduralPositioningKind == ProceduralEffectKind.dust
              ? 'Tozu taşımak için dokun veya sürükle'
              : proceduralPositioningKind == ProceduralEffectKind.scratch
              ? 'Çiziği taşımak için dokun veya sürükle'
              : proceduralPositioningKind == ProceduralEffectKind.sunRay
              ? 'Güneşi taşımak için dokun veya sürükle'
              : 'Işığı taşımak için dokun veya sürükle';

          preview = GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTapDown: (details) {
              _sendOverlayPosition(
                localPosition: details.localPosition,
                frameSize: outputRect.size,
              );
            },
            onPanStart: (details) {
              _sendOverlayPosition(
                localPosition: details.localPosition,
                frameSize: outputRect.size,
              );
            },
            onPanUpdate: (details) {
              _sendOverlayPosition(
                localPosition: details.localPosition,
                frameSize: outputRect.size,
              );
            },
            child: _PositioningMessage(message: message, child: editedPhoto),
          );
        }

        return Center(
          child: ClipRect(
            child: SizedBox(
              width: outputRect.width,
              height: outputRect.height,
              child: preview,
            ),
          ),
        );
      },
    );
  }

  void _sendOverlayPosition({
    required Offset localPosition,
    required Size frameSize,
  }) {
    if (frameSize.width <= 0 || frameSize.height <= 0) {
      return;
    }

    final Offset normalized = Offset(
      (localPosition.dx / frameSize.width).clamp(0.0, 1.0).toDouble(),
      (localPosition.dy / frameSize.height).clamp(0.0, 1.0).toDouble(),
    );

    if (datePositioningEnabled) {
      onDatePositionChanged(normalized);
      return;
    }

    if (lightPositioningEnabled) {
      onLightPositionChanged(normalized);
      return;
    }

    if (proceduralPositioningKind != null) {
      onProceduralPositionChanged(normalized);
    }
  }
}

class _CroppedOutputImage extends StatelessWidget {
  const _CroppedOutputImage({
    required this.photoPath,
    required this.imageWidth,
    required this.imageHeight,
    required this.cacheWidth,
    required this.cropRect,
    required this.rotationQuarterTurns,
  });

  final String photoPath;
  final int imageWidth;
  final int imageHeight;
  final int cacheWidth;
  final Rect cropRect;
  final int rotationQuarterTurns;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final Size frameSize = Size(
          constraints.maxWidth,
          constraints.maxHeight,
        );

        if (frameSize.isEmpty) {
          return const SizedBox.shrink();
        }

        final double imageAspectRatio = resolveRotatedImageAspectRatio(
          imageWidth: imageWidth,
          imageHeight: imageHeight,
          rotationQuarterTurns: rotationQuarterTurns,
        );

        final Rect safeCropRect = sanitizeNormalizedCropRect(cropRect);

        final double cropWidth = safeCropRect.width * imageAspectRatio;

        final double cropHeight = safeCropRect.height;

        final double scaleByWidth =
            frameSize.width / math.max(0.0001, cropWidth);

        final double scaleByHeight =
            frameSize.height / math.max(0.0001, cropHeight);

        final double outputScale = math.min(scaleByWidth, scaleByHeight);

        final double renderedWidth = imageAspectRatio * outputScale;

        final double renderedHeight = outputScale;

        final double left = -safeCropRect.left * imageAspectRatio * outputScale;

        final double top = -safeCropRect.top * outputScale;

        return Stack(
          fit: StackFit.expand,
          clipBehavior: Clip.hardEdge,
          children: [
            Positioned(
              left: left,
              top: top,
              width: renderedWidth,
              height: renderedHeight,
              child: _RotatedFileImage(
                photoPath: photoPath,
                imageWidth: imageWidth,
                imageHeight: imageHeight,
                cacheWidth: cacheWidth,
                rotationQuarterTurns: rotationQuarterTurns,
              ),
            ),
          ],
        );
      },
    );
  }
}

class _RotatedFileImage extends StatelessWidget {
  const _RotatedFileImage({
    required this.photoPath,
    required this.imageWidth,
    required this.imageHeight,
    required this.cacheWidth,
    required this.rotationQuarterTurns,
  });

  final String photoPath;
  final int imageWidth;
  final int imageHeight;
  final int cacheWidth;
  final int rotationQuarterTurns;

  @override
  Widget build(BuildContext context) {
    final double naturalWidth = imageWidth > 0 ? imageWidth.toDouble() : 1000;

    final double naturalHeight = imageHeight > 0
        ? imageHeight.toDouble()
        : 1000;

    return FittedBox(
      fit: BoxFit.fill,
      clipBehavior: Clip.hardEdge,
      child: RotatedBox(
        quarterTurns: normalizeQuarterTurns(rotationQuarterTurns),
        child: SizedBox(
          width: naturalWidth,
          height: naturalHeight,
          child: Image.file(
            File(photoPath),
            cacheWidth: cacheWidth,
            fit: BoxFit.fill,
            gaplessPlayback: true,
            errorBuilder: (context, error, stackTrace) {
              return const ColoredBox(
                color: Colors.black,
                child: Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.broken_image_outlined,
                        color: Colors.white,
                        size: 52,
                      ),
                      SizedBox(height: 12),
                      Text(
                        'Fotoğraf görüntülenemedi.',
                        style: TextStyle(color: Colors.white),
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

class _RealCropEditor extends StatefulWidget {
  const _RealCropEditor({
    required this.photoPath,
    required this.imageWidth,
    required this.imageHeight,
    required this.recipe,
    required this.grainSeed,
    required this.imageAspectRatio,
    required this.cropRect,
    required this.lockedAspectRatio,
    required this.onCropRectChanged,
  });

  final String photoPath;
  final int imageWidth;
  final int imageHeight;
  final EditRecipe recipe;
  final int grainSeed;
  final double imageAspectRatio;
  final Rect cropRect;
  final double? lockedAspectRatio;
  final ValueChanged<Rect> onCropRectChanged;

  @override
  State<_RealCropEditor> createState() {
    return _RealCropEditorState();
  }
}

enum _CropDragMode { none, move, topLeft, topRight, bottomLeft, bottomRight }

class _RealCropEditorState extends State<_RealCropEditor> {
  _CropDragMode _dragMode = _CropDragMode.none;

  Rect _startCropScreenRect = Rect.zero;

  Offset _startPointer = Offset.zero;

  Rect _activeImageRect = Rect.zero;

  static const double _handleHitRadius = 32;

  static const double _minimumScreenSize = 48;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final Size canvasSize = Size(
          constraints.maxWidth,
          constraints.maxHeight,
        );

        if (canvasSize.isEmpty) {
          return const SizedBox.shrink();
        }

        final Rect imageRect = _fitRectForAspect(
          bounds: Size(
            math.max(1, canvasSize.width - 24),
            math.max(1, canvasSize.height - 24),
          ),
          aspectRatio: widget.imageAspectRatio,
        ).shift(const Offset(12, 12));

        final Rect safeCropRect = sanitizeNormalizedCropRect(widget.cropRect);

        final Rect cropScreenRect = Rect.fromLTRB(
          imageRect.left + safeCropRect.left * imageRect.width,
          imageRect.top + safeCropRect.top * imageRect.height,
          imageRect.left + safeCropRect.right * imageRect.width,
          imageRect.top + safeCropRect.bottom * imageRect.height,
        );

        final int cacheWidth =
            (math.max(imageRect.width, imageRect.height) *
                    MediaQuery.devicePixelRatioOf(context))
                .round()
                .clamp(800, 3000)
                .toInt();

        final EditRecipe editorRecipe = widget.recipe.copyWith(
          dateEnabled: false,
          frameId: null,
          frameOpacity: 0,
        );

        return GestureDetector(
          behavior: HitTestBehavior.opaque,
          onPanStart: (details) {
            _beginDrag(
              localPosition: details.localPosition,
              imageRect: imageRect,
              cropScreenRect: cropScreenRect,
            );
          },
          onPanUpdate: (details) {
            _updateDrag(
              localPosition: details.localPosition,
              imageRect: imageRect,
            );
          },
          onPanEnd: (_) {
            _dragMode = _CropDragMode.none;
          },
          onPanCancel: () {
            _dragMode = _CropDragMode.none;
          },
          child: Stack(
            fit: StackFit.expand,
            children: [
              const ColoredBox(color: Colors.black),
              Positioned.fromRect(
                rect: imageRect,
                child: PhotoEffectLayer(
                  recipe: editorRecipe,
                  grainSeed: widget.grainSeed,
                  child: _RotatedFileImage(
                    photoPath: widget.photoPath,
                    imageWidth: widget.imageWidth,
                    imageHeight: widget.imageHeight,
                    cacheWidth: cacheWidth,
                    rotationQuarterTurns: widget.recipe.rotationQuarterTurns,
                  ),
                ),
              ),
              Positioned.fill(
                child: IgnorePointer(
                  child: CustomPaint(
                    painter: NormalizedCropOverlayPainter(
                      imageRect: imageRect,
                      cropRect: cropScreenRect,
                    ),
                  ),
                ),
              ),
              const IgnorePointer(
                child: Align(
                  alignment: Alignment.topCenter,
                  child: Padding(
                    padding: EdgeInsets.all(10),
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        color: Color(0xB3000000),
                        borderRadius: BorderRadius.all(Radius.circular(12)),
                      ),
                      child: Padding(
                        padding: EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 7,
                        ),
                        child: Text(
                          'Köşeleri sürükle, alanın içinden tutup taşı',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  void _beginDrag({
    required Offset localPosition,
    required Rect imageRect,
    required Rect cropScreenRect,
  }) {
    _activeImageRect = imageRect;
    _startCropScreenRect = cropScreenRect;
    _startPointer = localPosition;

    _dragMode = _resolveDragMode(localPosition, cropScreenRect);
  }

  void _updateDrag({required Offset localPosition, required Rect imageRect}) {
    if (_dragMode == _CropDragMode.none) {
      return;
    }

    _activeImageRect = imageRect;

    final Rect nextScreenRect = _dragMode == _CropDragMode.move
        ? _moveCropRect(pointer: localPosition)
        : _resizeCropRect(pointer: localPosition);

    final Rect normalized = Rect.fromLTRB(
      (nextScreenRect.left - imageRect.left) / imageRect.width,
      (nextScreenRect.top - imageRect.top) / imageRect.height,
      (nextScreenRect.right - imageRect.left) / imageRect.width,
      (nextScreenRect.bottom - imageRect.top) / imageRect.height,
    );

    widget.onCropRectChanged(sanitizeNormalizedCropRect(normalized));
  }

  _CropDragMode _resolveDragMode(Offset position, Rect cropRect) {
    final Map<_CropDragMode, Offset> corners = {
      _CropDragMode.topLeft: cropRect.topLeft,
      _CropDragMode.topRight: cropRect.topRight,
      _CropDragMode.bottomLeft: cropRect.bottomLeft,
      _CropDragMode.bottomRight: cropRect.bottomRight,
    };

    for (final MapEntry<_CropDragMode, Offset> entry in corners.entries) {
      if ((position - entry.value).distance <= _handleHitRadius) {
        return entry.key;
      }
    }

    if (cropRect.contains(position)) {
      return _CropDragMode.move;
    }

    return _CropDragMode.none;
  }

  Rect _moveCropRect({required Offset pointer}) {
    final Offset delta = pointer - _startPointer;

    final double safeDx = delta.dx
        .clamp(
          _activeImageRect.left - _startCropScreenRect.left,
          _activeImageRect.right - _startCropScreenRect.right,
        )
        .toDouble();

    final double safeDy = delta.dy
        .clamp(
          _activeImageRect.top - _startCropScreenRect.top,
          _activeImageRect.bottom - _startCropScreenRect.bottom,
        )
        .toDouble();

    return _startCropScreenRect.shift(Offset(safeDx, safeDy));
  }

  Rect _resizeCropRect({required Offset pointer}) {
    final Offset safePointer = Offset(
      pointer.dx
          .clamp(_activeImageRect.left, _activeImageRect.right)
          .toDouble(),
      pointer.dy
          .clamp(_activeImageRect.top, _activeImageRect.bottom)
          .toDouble(),
    );

    final double? ratio = widget.lockedAspectRatio;

    if (ratio == null || ratio <= 0) {
      return _resizeFree(pointer: safePointer);
    }

    return _resizeLocked(pointer: safePointer, ratio: ratio);
  }

  Rect _resizeFree({required Offset pointer}) {
    switch (_dragMode) {
      case _CropDragMode.topLeft:
        return Rect.fromLTRB(
          pointer.dx
              .clamp(
                _activeImageRect.left,
                _startCropScreenRect.right - _minimumScreenSize,
              )
              .toDouble(),
          pointer.dy
              .clamp(
                _activeImageRect.top,
                _startCropScreenRect.bottom - _minimumScreenSize,
              )
              .toDouble(),
          _startCropScreenRect.right,
          _startCropScreenRect.bottom,
        );

      case _CropDragMode.topRight:
        return Rect.fromLTRB(
          _startCropScreenRect.left,
          pointer.dy
              .clamp(
                _activeImageRect.top,
                _startCropScreenRect.bottom - _minimumScreenSize,
              )
              .toDouble(),
          pointer.dx
              .clamp(
                _startCropScreenRect.left + _minimumScreenSize,
                _activeImageRect.right,
              )
              .toDouble(),
          _startCropScreenRect.bottom,
        );

      case _CropDragMode.bottomLeft:
        return Rect.fromLTRB(
          pointer.dx
              .clamp(
                _activeImageRect.left,
                _startCropScreenRect.right - _minimumScreenSize,
              )
              .toDouble(),
          _startCropScreenRect.top,
          _startCropScreenRect.right,
          pointer.dy
              .clamp(
                _startCropScreenRect.top + _minimumScreenSize,
                _activeImageRect.bottom,
              )
              .toDouble(),
        );

      case _CropDragMode.bottomRight:
        return Rect.fromLTRB(
          _startCropScreenRect.left,
          _startCropScreenRect.top,
          pointer.dx
              .clamp(
                _startCropScreenRect.left + _minimumScreenSize,
                _activeImageRect.right,
              )
              .toDouble(),
          pointer.dy
              .clamp(
                _startCropScreenRect.top + _minimumScreenSize,
                _activeImageRect.bottom,
              )
              .toDouble(),
        );

      case _CropDragMode.none:
      case _CropDragMode.move:
        return _startCropScreenRect;
    }
  }

  Rect _resizeLocked({required Offset pointer, required double ratio}) {
    final (
      Offset anchor,
      bool growsRight,
      bool growsDown,
    ) = switch (_dragMode) {
      _CropDragMode.topLeft => (_startCropScreenRect.bottomRight, false, false),
      _CropDragMode.topRight => (_startCropScreenRect.bottomLeft, true, false),
      _CropDragMode.bottomLeft => (_startCropScreenRect.topRight, false, true),
      _CropDragMode.bottomRight => (_startCropScreenRect.topLeft, true, true),
      _CropDragMode.none => (_startCropScreenRect.center, true, true),
      _CropDragMode.move => (_startCropScreenRect.center, true, true),
    };

    if (_dragMode == _CropDragMode.none || _dragMode == _CropDragMode.move) {
      return _startCropScreenRect;
    }

    final double rawWidth = (pointer.dx - anchor.dx).abs();

    final double rawHeight = (pointer.dy - anchor.dy).abs();

    double desiredWidth = rawHeight <= 0.0001
        ? rawWidth
        : math.min(rawWidth, rawHeight * ratio);

    final double maxWidthByX = growsRight
        ? _activeImageRect.right - anchor.dx
        : anchor.dx - _activeImageRect.left;

    final double maxHeightByY = growsDown
        ? _activeImageRect.bottom - anchor.dy
        : anchor.dy - _activeImageRect.top;

    final double maximumWidth = math.max(
      1,
      math.min(maxWidthByX, maxHeightByY * ratio),
    );

    final double minimumWidth = math.max(
      _minimumScreenSize,
      _minimumScreenSize * ratio,
    );

    final double effectiveMinimum = math.min(minimumWidth, maximumWidth);

    desiredWidth = desiredWidth
        .clamp(effectiveMinimum, maximumWidth)
        .toDouble();

    final double desiredHeight = desiredWidth / ratio;

    final double left = growsRight ? anchor.dx : anchor.dx - desiredWidth;

    final double right = growsRight ? anchor.dx + desiredWidth : anchor.dx;

    final double top = growsDown ? anchor.dy : anchor.dy - desiredHeight;

    final double bottom = growsDown ? anchor.dy + desiredHeight : anchor.dy;

    return Rect.fromLTRB(left, top, right, bottom);
  }
}

class NormalizedCropOverlayPainter extends CustomPainter {
  const NormalizedCropOverlayPainter({
    required this.imageRect,
    required this.cropRect,
  });

  final Rect imageRect;
  final Rect cropRect;

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty || imageRect.isEmpty || cropRect.isEmpty) {
      return;
    }

    final Path shadePath = Path()
      ..fillType = PathFillType.evenOdd
      ..addRect(Offset.zero & size)
      ..addRect(cropRect);

    canvas.drawPath(shadePath, Paint()..color = const Color(0x99000000));

    final Paint borderPaint = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2;

    canvas.drawRect(cropRect, borderPaint);

    final Paint gridPaint = Paint()
      ..color = const Color(0xB3FFFFFF)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1;

    for (int index = 1; index <= 2; index++) {
      final double x = cropRect.left + cropRect.width * index / 3;

      final double y = cropRect.top + cropRect.height * index / 3;

      canvas.drawLine(
        Offset(x, cropRect.top),
        Offset(x, cropRect.bottom),
        gridPaint,
      );

      canvas.drawLine(
        Offset(cropRect.left, y),
        Offset(cropRect.right, y),
        gridPaint,
      );
    }

    final Paint handleOuter = Paint()..color = const Color(0xCC000000);

    final Paint handleInner = Paint()..color = Colors.white;

    for (final Offset corner in [
      cropRect.topLeft,
      cropRect.topRight,
      cropRect.bottomLeft,
      cropRect.bottomRight,
    ]) {
      canvas.drawCircle(corner, 11, handleOuter);

      canvas.drawCircle(corner, 7, handleInner);
    }
  }

  @override
  bool shouldRepaint(covariant NormalizedCropOverlayPainter oldDelegate) {
    return oldDelegate.imageRect != imageRect ||
        oldDelegate.cropRect != cropRect;
  }
}

class _PositioningMessage extends StatelessWidget {
  const _PositioningMessage({required this.message, required this.child});

  final String message;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Stack(
      fit: StackFit.expand,
      children: [
        child,
        IgnorePointer(
          child: Align(
            alignment: Alignment.topCenter,
            child: Padding(
              padding: const EdgeInsets.all(10),
              child: DecoratedBox(
                decoration: const BoxDecoration(
                  color: Color(0xB3000000),
                  borderRadius: BorderRadius.all(Radius.circular(12)),
                ),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 7,
                  ),
                  child: Text(
                    message,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

Rect _fitRectForAspect({required Size bounds, required double aspectRatio}) {
  final double safeAspect = aspectRatio <= 0 ? 1 : aspectRatio;

  double width = bounds.width;
  double height = width / safeAspect;

  if (height > bounds.height) {
    height = bounds.height;
    width = height * safeAspect;
  }

  return Rect.fromLTWH(
    (bounds.width - width) / 2,
    (bounds.height - height) / 2,
    width,
    height,
  );
}

class PhotoEffectLayer extends StatelessWidget {
  const PhotoEffectLayer({
    required this.child,
    required this.recipe,
    required this.grainSeed,
    super.key,
  });

  final Widget child;
  final EditRecipe recipe;
  final int grainSeed;

  @override
  Widget build(BuildContext context) {
    final double grainAmount = recipe.grainAmount.clamp(0.0, 1.0).toDouble();

    final double vignetteAmount = recipe.vignetteAmount
        .clamp(0.0, 1.0)
        .toDouble();

    final double lightOpacity = recipe.lightLeakOpacity
        .clamp(0.0, 1.0)
        .toDouble();

    final LightLeakStyle? lightStyle = findLightLeakStyle(recipe.lightLeakId);

    final String dateText = recipe.dateText.trim();

    final Widget filteredImage = _applyColorFilters(
      child: child,
      recipe: recipe,
    );

    return RepaintBoundary(
      child: ClipRect(
        child: Stack(
          fit: StackFit.passthrough,
          children: [
            filteredImage,
            if (recipe.sunRayId != null && recipe.sunRayOpacity > 0.001)
              Positioned.fill(
                child: IgnorePointer(
                  child: CustomPaint(
                    painter: _SunRayPainter(
                      opacity: recipe.sunRayOpacity,
                      scale: recipe.sunRayScale,
                      x:
                          (recipe.sunRayOffsetX +
                                  effectVariationOffset(
                                    baseSeed: grainSeed,
                                    effectId: recipe.sunRayId!,
                                    variation: recipe.sunRayVariation,
                                  ).dx)
                              .clamp(0, 1),
                      y:
                          (recipe.sunRayOffsetY +
                                  effectVariationOffset(
                                    baseSeed: grainSeed,
                                    effectId: recipe.sunRayId!,
                                    variation: recipe.sunRayVariation,
                                  ).dy)
                              .clamp(0, 1),
                    ),
                  ),
                ),
              ),
            if (lightStyle != null && lightOpacity > 0.001)
              Positioned.fill(
                child: IgnorePointer(
                  child: CustomPaint(
                    painter: _LightLeakPainter(
                      style: lightStyle,
                      opacity: lightOpacity,
                      scale: recipe.lightLeakScale,
                      rotation: recipe.lightLeakRotation,
                      offsetX: recipe.lightLeakOffsetX,
                      offsetY: recipe.lightLeakOffsetY,
                    ),
                  ),
                ),
              ),
            if (vignetteAmount > 0.001)
              Positioned.fill(
                child: IgnorePointer(
                  child: _VignetteOverlay(amount: vignetteAmount),
                ),
              ),
            if (grainAmount > 0.001)
              Positioned.fill(
                child: IgnorePointer(
                  child: CustomPaint(
                    painter: _GrainPainter(
                      amount: grainAmount,
                      seed: stableEffectSeed('$grainSeed:grain:0'),
                    ),
                  ),
                ),
              ),
            if (recipe.dustId != null && recipe.dustOpacity > 0.001)
              Positioned.fill(
                child: IgnorePointer(
                  child: CustomPaint(
                    painter: _DustScratchPainter(
                      dust: true,
                      amount: recipe.dustOpacity,
                      scale: recipe.dustScale,
                      rotation: recipe.dustRotation,
                      x: recipe.dustOffsetX,
                      y: recipe.dustOffsetY,
                      seed: stableEffectSeed(
                        '$grainSeed:${recipe.dustId}:${recipe.dustVariation}',
                      ),
                    ),
                  ),
                ),
              ),
            if (recipe.scratchId != null && recipe.scratchOpacity > 0.001)
              Positioned.fill(
                child: IgnorePointer(
                  child: CustomPaint(
                    painter: _DustScratchPainter(
                      dust: false,
                      amount: recipe.scratchOpacity,
                      scale: recipe.scratchScale,
                      rotation: recipe.scratchRotation,
                      x: recipe.scratchOffsetX,
                      y: recipe.scratchOffsetY,
                      seed: stableEffectSeed(
                        '$grainSeed:${recipe.scratchId}:${recipe.scratchVariation}',
                      ),
                    ),
                  ),
                ),
              ),
            if (recipe.frameId != null && recipe.frameOpacity > 0.001)
              Positioned.fill(
                child: IgnorePointer(
                  child: PhotoFrameOverlay(
                    frameId: recipe.frameId,
                    opacity: recipe.frameOpacity,
                  ),
                ),
              ),
            if (recipe.dateEnabled && dateText.isNotEmpty)
              Positioned.fill(
                child: IgnorePointer(
                  child: _DateStampOverlay(
                    text: dateText,
                    style: findDateStampStyle(recipe.dateStyleId),
                    positionX: recipe.datePositionX,
                    positionY: recipe.datePositionY,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _SunRayPainter extends CustomPainter {
  const _SunRayPainter({
    required this.opacity,
    required this.scale,
    required this.x,
    required this.y,
  });

  final double opacity;
  final double scale;
  final double x;
  final double y;

  @override
  void paint(Canvas canvas, Size size) {
    final Offset center = Offset(x * size.width, y * size.height);
    final double radius = math.min(size.width, size.height) * scale;
    canvas.drawCircle(
      center,
      radius,
      Paint()
        ..shader = RadialGradient(
          colors: [
            Colors.white.withValues(alpha: opacity * .75),
            const Color(0xFFFFD27A).withValues(alpha: opacity * .35),
            Colors.transparent,
          ],
        ).createShader(Rect.fromCircle(center: center, radius: radius))
        ..blendMode = BlendMode.screen,
    );
  }

  @override
  bool shouldRepaint(covariant _SunRayPainter oldDelegate) {
    return opacity != oldDelegate.opacity ||
        scale != oldDelegate.scale ||
        x != oldDelegate.x ||
        y != oldDelegate.y;
  }
}

class _DustScratchPainter extends CustomPainter {
  const _DustScratchPainter({
    required this.dust,
    required this.amount,
    required this.scale,
    required this.rotation,
    required this.x,
    required this.y,
    required this.seed,
  });

  final bool dust;
  final double amount;
  final double scale;
  final double rotation;
  final double x;
  final double y;
  final int seed;

  @override
  void paint(Canvas canvas, Size size) {
    final Paint paint = Paint()
      ..color = Colors.white.withValues(alpha: amount * .65)
      ..strokeWidth = math.max(1, size.shortestSide / 900);
    final int count = dust
        ? proceduralDustPointCount(amount)
        : (3 + amount * 18).round();
    final double radians = rotation * math.pi / 180;
    final Offset center = Offset(x * size.width, y * size.height);
    Offset transform(Offset point) {
      final double dx = (point.dx - size.width / 2) * scale;
      final double dy = (point.dy - size.height / 2) * scale;
      return Offset(
        center.dx + dx * math.cos(radians) - dy * math.sin(radians),
        center.dy + dx * math.sin(radians) + dy * math.cos(radians),
      );
    }

    for (int index = 0; index < count; index++) {
      if (dust) {
        final Offset point = transform(
          Offset(
            coordinateEffectNoise(seed, index, 11) * size.width,
            coordinateEffectNoise(seed, index, 29) * size.height,
          ),
        );
        canvas.drawCircle(
          point,
          .5 + coordinateEffectNoise(seed, index, 47) * size.shortestSide / 350,
          paint,
        );
      } else {
        final double lineX =
            coordinateEffectNoise(seed, index, 71) * size.width;
        final Offset start = transform(
          Offset(
            lineX,
            coordinateEffectNoise(seed, index, 89) * size.height / 3,
          ),
        );
        final Offset end = transform(
          Offset(
            lineX - 3,
            size.height -
                coordinateEffectNoise(seed, index, 107) * size.height / 3,
          ),
        );
        canvas.drawLine(start, end, paint);
      }
    }
  }

  @override
  bool shouldRepaint(covariant _DustScratchPainter oldDelegate) {
    return dust != oldDelegate.dust ||
        amount != oldDelegate.amount ||
        scale != oldDelegate.scale ||
        rotation != oldDelegate.rotation ||
        x != oldDelegate.x ||
        y != oldDelegate.y ||
        seed != oldDelegate.seed;
  }
}

class PhotoFrameOverlay extends StatelessWidget {
  const PhotoFrameOverlay({
    required this.frameId,
    required this.opacity,
    super.key,
  });

  final String? frameId;
  final double opacity;

  @override
  Widget build(BuildContext context) {
    final PhotoFrameStyle? style = findPhotoFrameStyle(frameId);

    final double safeOpacity = opacity.clamp(0.0, 1.0).toDouble();

    if (style == null || safeOpacity <= 0.001) {
      return const SizedBox.shrink();
    }

    return ClipRect(
      child: CustomPaint(
        painter: _PhotoFramePainter(style: style, opacity: safeOpacity),
      ),
    );
  }
}

class _PhotoFramePainter extends CustomPainter {
  const _PhotoFramePainter({required this.style, required this.opacity});

  final PhotoFrameStyle style;
  final double opacity;

  Color _withOpacity(Color color) {
    return color.withValues(
      alpha: (color.a * opacity.clamp(0.0, 1.0)).clamp(0.0, 1.0).toDouble(),
    );
  }

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty || opacity <= 0) {
      return;
    }

    canvas.save();
    canvas.clipRect(Offset.zero & size);

    final double shortSide = math.min(size.width, size.height);

    switch (style.kind) {
      case PhotoFrameKind.classicBorder:
        _paintClassicBorder(canvas, size, shortSide);
      case PhotoFrameKind.polaroid:
        _paintPolaroid(canvas, size, shortSide);
      case PhotoFrameKind.film:
        _paintFilm(canvas, size, shortSide);
      case PhotoFrameKind.squarePrint:
        _paintSquarePrint(canvas, size, shortSide);
    }

    canvas.restore();
  }

  void _paintClassicBorder(Canvas canvas, Size size, double shortSide) {
    final double width = math.max(1.5, shortSide * style.borderFactor);

    final Paint outerPaint = Paint()
      ..color = _withOpacity(style.secondaryColor)
      ..style = PaintingStyle.stroke
      ..strokeWidth = width * 2.4;

    final Paint innerPaint = Paint()
      ..color = _withOpacity(style.primaryColor)
      ..style = PaintingStyle.stroke
      ..strokeWidth = width;

    final Rect outerRect = Rect.fromLTWH(
      width,
      width,
      math.max(0, size.width - width * 2),
      math.max(0, size.height - width * 2),
    );

    final Rect innerRect = outerRect.deflate(width * 1.4);

    canvas.drawRect(outerRect, outerPaint);

    if (!innerRect.isEmpty) {
      canvas.drawRect(innerRect, innerPaint);
    }
  }

  void _paintPolaroid(Canvas canvas, Size size, double shortSide) {
    final double side = math.max(5, shortSide * style.borderFactor);

    final double bottom = math.max(side * 2, shortSide * style.bottomFactor);

    final Paint framePaint = Paint()
      ..color = _withOpacity(style.primaryColor)
      ..style = PaintingStyle.fill;

    final Paint edgePaint = Paint()
      ..color = _withOpacity(style.secondaryColor)
      ..style = PaintingStyle.stroke
      ..strokeWidth = math.max(1, shortSide * 0.004);

    canvas.drawRect(Rect.fromLTWH(0, 0, size.width, side), framePaint);

    canvas.drawRect(Rect.fromLTWH(0, 0, side, size.height), framePaint);

    canvas.drawRect(
      Rect.fromLTWH(size.width - side, 0, side, size.height),
      framePaint,
    );

    canvas.drawRect(
      Rect.fromLTWH(0, size.height - bottom, size.width, bottom),
      framePaint,
    );

    final Rect photoOpening = Rect.fromLTRB(
      side,
      side,
      size.width - side,
      size.height - bottom,
    );

    if (!photoOpening.isEmpty) {
      canvas.drawRect(photoOpening, edgePaint);
    }
  }

  void _paintFilm(Canvas canvas, Size size, double shortSide) {
    final double border = math.max(8, shortSide * style.borderFactor);

    final Paint framePaint = Paint()
      ..color = _withOpacity(style.primaryColor)
      ..style = PaintingStyle.fill;

    canvas.drawRect(Rect.fromLTWH(0, 0, size.width, border), framePaint);

    canvas.drawRect(
      Rect.fromLTWH(0, size.height - border, size.width, border),
      framePaint,
    );

    canvas.drawRect(
      Rect.fromLTWH(0, 0, border * 0.45, size.height),
      framePaint,
    );

    canvas.drawRect(
      Rect.fromLTWH(size.width - border * 0.45, 0, border * 0.45, size.height),
      framePaint,
    );

    final Paint holePaint = Paint()
      ..color = _withOpacity(style.secondaryColor)
      ..style = PaintingStyle.fill;

    final double holeWidth = border * 0.45;

    final double holeHeight = border * 0.42;

    final double spacing = holeWidth * 1.8;

    double x = border * 0.65;

    while (x + holeWidth < size.width - border * 0.65) {
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(x, border * 0.18, holeWidth, holeHeight),
          Radius.circular(holeWidth * 0.16),
        ),
        holePaint,
      );

      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(
            x,
            size.height - border * 0.18 - holeHeight,
            holeWidth,
            holeHeight,
          ),
          Radius.circular(holeWidth * 0.16),
        ),
        holePaint,
      );

      x += spacing;
    }
  }

  void _paintSquarePrint(Canvas canvas, Size size, double shortSide) {
    final double squareSide = shortSide * 0.84;

    final Rect square = Rect.fromCenter(
      center: Offset(size.width / 2, size.height / 2),
      width: squareSide,
      height: squareSide,
    );

    final Paint mattePaint = Paint()
      ..color = _withOpacity(style.primaryColor)
      ..style = PaintingStyle.fill;

    canvas.drawRect(Rect.fromLTRB(0, 0, size.width, square.top), mattePaint);

    canvas.drawRect(
      Rect.fromLTRB(0, square.bottom, size.width, size.height),
      mattePaint,
    );

    canvas.drawRect(
      Rect.fromLTRB(0, square.top, square.left, square.bottom),
      mattePaint,
    );

    canvas.drawRect(
      Rect.fromLTRB(square.right, square.top, size.width, square.bottom),
      mattePaint,
    );

    final Paint borderPaint = Paint()
      ..color = _withOpacity(style.secondaryColor)
      ..style = PaintingStyle.stroke
      ..strokeWidth = math.max(1.5, shortSide * style.borderFactor);

    canvas.drawRect(square, borderPaint);
  }

  @override
  bool shouldRepaint(covariant _PhotoFramePainter oldDelegate) {
    return oldDelegate.style.id != style.id || oldDelegate.opacity != opacity;
  }
}

class _LightLeakPainter extends CustomPainter {
  const _LightLeakPainter({
    required this.style,
    required this.opacity,
    required this.scale,
    required this.rotation,
    required this.offsetX,
    required this.offsetY,
  });

  final LightLeakStyle style;
  final double opacity;
  final double scale;
  final double rotation;
  final double offsetX;
  final double offsetY;

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty || opacity <= 0) {
      return;
    }

    final double safeOpacity = opacity.clamp(0.0, 1.0).toDouble();

    final double safeScale = scale.clamp(0.25, 4.0).toDouble();

    final Offset center = Offset(
      offsetX.clamp(0.0, 1.0).toDouble() * size.width,
      offsetY.clamp(0.0, 1.0).toDouble() * size.height,
    );

    final double longestSide = math.max(size.width, size.height);

    final Rect gradientRect = Rect.fromCenter(
      center: Offset.zero,
      width: longestSide * style.widthFactor * safeScale,
      height: longestSide * style.heightFactor * safeScale,
    );

    final List<Color> adjustedColors = style.colors
        .map((color) {
          final double adjustedAlpha = (color.a * safeOpacity)
              .clamp(0.0, 1.0)
              .toDouble();

          return color.withValues(alpha: adjustedAlpha);
        })
        .toList(growable: false);

    final Paint paint = Paint()
      ..blendMode = BlendMode.screen
      ..maskFilter = MaskFilter.blur(BlurStyle.normal, style.blurSigma);

    if (style.shape == LightLeakShape.radial) {
      paint.shader = RadialGradient(
        colors: adjustedColors,
        stops: style.stops,
      ).createShader(gradientRect);
    } else {
      paint.shader = LinearGradient(
        begin: style.begin,
        end: style.end,
        colors: adjustedColors,
        stops: style.stops,
      ).createShader(gradientRect);
    }

    canvas.save();
    canvas.translate(center.dx, center.dy);
    canvas.rotate(rotation * math.pi / 180);

    if (style.shape == LightLeakShape.radial) {
      canvas.drawOval(gradientRect, paint);
    } else {
      canvas.drawRect(gradientRect, paint);
    }

    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _LightLeakPainter oldDelegate) {
    return oldDelegate.style.id != style.id ||
        oldDelegate.opacity != opacity ||
        oldDelegate.scale != scale ||
        oldDelegate.rotation != rotation ||
        oldDelegate.offsetX != offsetX ||
        oldDelegate.offsetY != offsetY;
  }
}

class _DateStampOverlay extends StatelessWidget {
  const _DateStampOverlay({
    required this.text,
    required this.style,
    required this.positionX,
    required this.positionY,
  });

  final String text;
  final DateStampStyle style;
  final double positionX;
  final double positionY;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        if (constraints.maxWidth < 8 || constraints.maxHeight < 8) {
          return const SizedBox.shrink();
        }

        final double shortSide = math.min(
          constraints.maxWidth,
          constraints.maxHeight,
        );

        final double initialFontSize = (shortSide * style.fontScale)
            .clamp(12.0, 42.0)
            .toDouble();

        Size measureText(TextStyle textStyle) {
          final TextPainter textPainter = TextPainter(
            text: TextSpan(text: text, style: textStyle),
            textDirection: TextDirection.ltr,
            maxLines: 1,
          )..layout();

          final Size measuredSize = textPainter.size;

          textPainter.dispose();

          return measuredSize;
        }

        TextStyle textStyle = style.createTextStyle(initialFontSize);

        Size textSize = measureText(textStyle);

        final double availableTextWidth = math.max(
          1.0,
          constraints.maxWidth -
              8 -
              style.horizontalPadding * 2 -
              style.borderWidth * 2,
        );

        if (textSize.width > availableTextWidth) {
          final double sizeScale = availableTextWidth / textSize.width;

          final double adjustedFontSize = math.max(
            8.0,
            initialFontSize * sizeScale,
          );

          textStyle = style.createTextStyle(adjustedFontSize);

          textSize = measureText(textStyle);
        }

        final double stampWidth =
            textSize.width +
            style.horizontalPadding * 2 +
            style.borderWidth * 2;

        final double stampHeight =
            textSize.height + style.verticalPadding * 2 + style.borderWidth * 2;

        final double normalizedX = positionX.clamp(0.0, 1.0).toDouble();

        final double normalizedY = positionY.clamp(0.0, 1.0).toDouble();

        final Offset layerPosition = normalizedCenteredPosition(
          normalizedX: normalizedX,
          normalizedY: normalizedY,
          outputSize: Size(constraints.maxWidth, constraints.maxHeight),
          layerSize: Size(stampWidth, stampHeight),
        );

        return Stack(
          children: [
            Positioned(
              left: layerPosition.dx,
              top: layerPosition.dy,
              child: Transform.rotate(
                angle: style.rotationDegrees * math.pi / 180,
                child: Container(
                  padding: EdgeInsets.symmetric(
                    horizontal: style.horizontalPadding,
                    vertical: style.verticalPadding,
                  ),
                  decoration: style.createDecoration(),
                  child: Text(
                    text,
                    maxLines: 1,
                    softWrap: false,
                    overflow: TextOverflow.visible,
                    textScaler: TextScaler.noScaling,
                    style: textStyle,
                  ),
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}

class _VignetteOverlay extends StatelessWidget {
  const _VignetteOverlay({required this.amount});

  final double amount;

  @override
  Widget build(BuildContext context) {
    final double normalizedAmount = amount.clamp(0.0, 1.0).toDouble();

    return DecoratedBox(
      decoration: BoxDecoration(
        gradient: RadialGradient(
          center: Alignment.center,
          radius: 0.90,
          colors: [
            Colors.transparent,
            Colors.transparent,
            Color.fromRGBO(0, 0, 0, 0.10 * normalizedAmount),
            Color.fromRGBO(0, 0, 0, 0.82 * normalizedAmount),
          ],
          stops: const [0, 0.48, 0.73, 1],
        ),
      ),
    );
  }
}

class _GrainPainter extends CustomPainter {
  const _GrainPainter({required this.amount, required this.seed});

  final double amount;
  final int seed;

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty) {
      return;
    }

    final double normalizedAmount = amount.clamp(0.0, 1.0).toDouble();

    if (normalizedAmount <= 0) {
      return;
    }

    final int pointCount = proceduralGrainPointCount(normalizedAmount);

    final List<Offset> darkPoints = [];
    final List<Offset> lightPoints = [];

    for (int index = 0; index < pointCount; index++) {
      final Offset point = Offset(
        coordinateEffectNoise(seed, index, 11) * size.width,
        coordinateEffectNoise(seed, index, 29) * size.height,
      );

      if (coordinateEffectNoise(seed, index, 47) < .5) {
        darkPoints.add(point);
      } else {
        lightPoints.add(point);
      }
    }

    final Paint darkPaint = Paint()
      ..color = Color.fromRGBO(
        0,
        0,
        0,
        (0.025 + 0.13 * normalizedAmount).clamp(0.0, 0.16).toDouble(),
      )
      ..strokeWidth = 0.65 + normalizedAmount * 0.95
      ..strokeCap = StrokeCap.round;

    final Paint lightPaint = Paint()
      ..color = Color.fromRGBO(
        255,
        255,
        255,
        (0.018 + 0.09 * normalizedAmount).clamp(0.0, 0.12).toDouble(),
      )
      ..strokeWidth = 0.65 + normalizedAmount * 0.95
      ..strokeCap = StrokeCap.round;

    if (darkPoints.isNotEmpty) {
      canvas.drawPoints(PointMode.points, darkPoints, darkPaint);
    }

    if (lightPoints.isNotEmpty) {
      canvas.drawPoints(PointMode.points, lightPoints, lightPaint);
    }
  }

  @override
  bool shouldRepaint(covariant _GrainPainter oldDelegate) {
    return oldDelegate.amount != amount || oldDelegate.seed != seed;
  }
}

int createStableEffectSeed(String value) {
  return stableEffectSeed(value);
}

Widget _applyColorFilters({required Widget child, required EditRecipe recipe}) {
  Widget result = child;

  result = ColorFiltered(
    colorFilter: ColorFilter.matrix(_brightnessMatrix(recipe.brightness)),
    child: result,
  );

  result = ColorFiltered(
    colorFilter: ColorFilter.matrix(_contrastMatrix(recipe.contrast)),
    child: result,
  );

  result = ColorFiltered(
    colorFilter: ColorFilter.matrix(_saturationMatrix(recipe.saturation)),
    child: result,
  );

  result = ColorFiltered(
    colorFilter: ColorFilter.matrix(_warmthMatrix(recipe.warmth)),
    child: result,
  );

  result = ColorFiltered(
    colorFilter: ColorFilter.matrix(_fadeMatrix(recipe.fade)),
    child: result,
  );

  return result;
}

List<double> _brightnessMatrix(double amount) {
  return EffectColorMath.brightnessMatrix(amount);
}

List<double> _contrastMatrix(double amount) {
  return EffectColorMath.contrastMatrix(amount);
}

List<double> _saturationMatrix(double amount) {
  return EffectColorMath.saturationMatrix(amount);
}

List<double> _warmthMatrix(double amount) {
  return EffectColorMath.warmthMatrix(amount);
}

List<double> _fadeMatrix(double amount) {
  return EffectColorMath.fadeMatrix(amount);
}
