import 'dart:io';
import 'dart:math' as math;
import 'dart:ui' show BlurStyle, MaskFilter, PointMode;

import 'package:flutter/material.dart';

import '../../../../domain/models/edit_recipe.dart';
import '../../domain/light_leak_style.dart';

class PhotoEffectPreview extends StatelessWidget {
  const PhotoEffectPreview({
    required this.photoPath,
    required this.imageWidth,
    required this.imageHeight,
    required this.recipe,
    required this.grainSeed,
    required this.lightPositioningEnabled,
    required this.onLightPositionChanged,
    super.key,
  });

  final String photoPath;
  final int imageWidth;
  final int imageHeight;
  final EditRecipe recipe;
  final int grainSeed;

  final bool lightPositioningEnabled;
  final ValueChanged<Offset> onLightPositionChanged;

  @override
  Widget build(BuildContext context) {
    final double safeAspectRatio = imageWidth > 0 && imageHeight > 0
        ? imageWidth / imageHeight
        : 1;

    return LayoutBuilder(
      builder: (context, constraints) {
        double width = constraints.maxWidth;
        double height = width / safeAspectRatio;

        if (height > constraints.maxHeight) {
          height = constraints.maxHeight;
          width = height * safeAspectRatio;
        }

        final int cacheWidth = (width * MediaQuery.devicePixelRatioOf(context))
            .round()
            .clamp(800, 2000);

        Widget preview = InteractiveViewer(
          minScale: 1,
          maxScale: 4,
          panEnabled: !lightPositioningEnabled,
          scaleEnabled: !lightPositioningEnabled,
          child: SizedBox.expand(
            child: PhotoEffectLayer(
              recipe: recipe,
              grainSeed: grainSeed,
              child: Image.file(
                File(photoPath),
                cacheWidth: cacheWidth,
                fit: BoxFit.cover,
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

        if (lightPositioningEnabled) {
          preview = GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTapDown: (details) {
              _sendNormalizedPosition(details.localPosition, width, height);
            },
            onPanStart: (details) {
              _sendNormalizedPosition(details.localPosition, width, height);
            },
            onPanUpdate: (details) {
              _sendNormalizedPosition(details.localPosition, width, height);
            },
            child: Stack(
              fit: StackFit.expand,
              children: [
                preview,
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
                            'Işığı taşımak için dokun veya sürükle',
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
        }

        return Center(
          child: ClipRect(
            child: SizedBox(width: width, height: height, child: preview),
          ),
        );
      },
    );
  }

  void _sendNormalizedPosition(
    Offset localPosition,
    double width,
    double height,
  ) {
    if (width <= 0 || height <= 0) {
      return;
    }

    final double x = (localPosition.dx / width).clamp(0.0, 1.0).toDouble();

    final double y = (localPosition.dy / height).clamp(0.0, 1.0).toDouble();

    onLightPositionChanged(Offset(x, y));
  }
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
                      seed: grainSeed,
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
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
          return color.withValues(
            alpha: (color.a * safeOpacity).clamp(0.0, 1.0).toDouble(),
          );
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

    final int effectiveSeed =
        (seed ^ size.width.round() ^ (size.height.round() << 12)) & 0x7fffffff;

    final math.Random random = math.Random(effectiveSeed);

    final double area = size.width * size.height;

    final int pointCount = ((area / 180) * (0.30 + normalizedAmount * 0.70))
        .round()
        .clamp(180, 4500)
        .toInt();

    final List<Offset> darkPoints = [];
    final List<Offset> lightPoints = [];

    for (int index = 0; index < pointCount; index++) {
      final Offset point = Offset(
        random.nextDouble() * size.width,
        random.nextDouble() * size.height,
      );

      if (random.nextBool()) {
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
  int hash = 0x811c9dc5;

  for (final int codeUnit in value.codeUnits) {
    hash ^= codeUnit;
    hash = (hash * 0x01000193) & 0x7fffffff;
  }

  return hash;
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
  final double factor = 1 + amount.clamp(-1.0, 1.0).toDouble();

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
  final double factor = 1 + amount.clamp(-1.0, 1.0).toDouble();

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
  final double normalized = amount.clamp(-1.0, 1.0).toDouble();

  return <double>[
    1 + 0.22 * normalized,
    0,
    0,
    0,
    0,
    0,
    1 + 0.04 * normalized,
    0,
    0,
    0,
    0,
    0,
    1 - 0.28 * normalized,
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
  final double normalized = amount.clamp(0.0, 1.0).toDouble();

  final double factor = 1 - 0.28 * normalized;
  final double offset = 255 * 0.11 * normalized;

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
