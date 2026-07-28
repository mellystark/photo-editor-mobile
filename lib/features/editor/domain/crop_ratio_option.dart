import 'dart:ui' show Offset, Rect;

class CropRatioOption {
  const CropRatioOption({
    required this.id,
    required this.label,
    required this.width,
    required this.height,
  });

  final String id;
  final String label;

  /// Serbest ve orijinal seçeneklerinde null olabilir.
  final double? width;
  final double? height;

  double? get ratio {
    final double? safeWidth = width;
    final double? safeHeight = height;

    if (safeWidth == null || safeHeight == null || safeHeight <= 0) {
      return null;
    }

    return safeWidth / safeHeight;
  }
}

const List<CropRatioOption> builtInCropRatios = [
  CropRatioOption(id: 'free', label: 'Serbest', width: null, height: null),
  CropRatioOption(id: 'original', label: 'Orijinal', width: null, height: null),
  CropRatioOption(id: 'square', label: '1:1', width: 1, height: 1),
  CropRatioOption(id: '4_3', label: '4:3', width: 4, height: 3),
  CropRatioOption(id: '3_4', label: '3:4', width: 3, height: 4),
  CropRatioOption(id: '16_9', label: '16:9', width: 16, height: 9),
];

CropRatioOption findCropRatioOption(String id) {
  for (final CropRatioOption option in builtInCropRatios) {
    if (option.id == id) {
      return option;
    }
  }

  return builtInCropRatios[1];
}

int normalizeQuarterTurns(int value) {
  return ((value % 4) + 4) % 4;
}

double resolveRotatedImageAspectRatio({
  required int imageWidth,
  required int imageHeight,
  required int rotationQuarterTurns,
}) {
  if (imageWidth <= 0 || imageHeight <= 0) {
    return 1;
  }

  final double originalRatio = imageWidth / imageHeight;

  final int normalizedTurns = normalizeQuarterTurns(rotationQuarterTurns);

  return normalizedTurns.isOdd ? 1 / originalRatio : originalRatio;
}

double? resolveLockedCropAspectRatio({
  required String cropRatio,
  required double imageAspectRatio,
}) {
  final CropRatioOption option = findCropRatioOption(cropRatio);

  if (option.id == 'free') {
    return null;
  }

  if (option.id == 'original') {
    return imageAspectRatio;
  }

  return option.ratio;
}

Rect createCenteredCropRect({
  required String cropRatio,
  required double imageAspectRatio,
}) {
  final double? targetRatio = resolveLockedCropAspectRatio(
    cropRatio: cropRatio,
    imageAspectRatio: imageAspectRatio,
  );

  if (targetRatio == null || targetRatio <= 0 || cropRatio == 'original') {
    return const Rect.fromLTRB(0, 0, 1, 1);
  }

  if (targetRatio >= imageAspectRatio) {
    final double normalizedHeight = (imageAspectRatio / targetRatio)
        .clamp(0.02, 1.0)
        .toDouble();

    final double top = (1 - normalizedHeight) / 2;

    return Rect.fromLTRB(0, top, 1, top + normalizedHeight);
  }

  final double normalizedWidth = (targetRatio / imageAspectRatio)
      .clamp(0.02, 1.0)
      .toDouble();

  final double left = (1 - normalizedWidth) / 2;

  return Rect.fromLTRB(left, 0, left + normalizedWidth, 1);
}

Rect sanitizeNormalizedCropRect(Rect rect, {double minimumSize = 0.02}) {
  double left = rect.left.clamp(0.0, 1.0).toDouble();
  double top = rect.top.clamp(0.0, 1.0).toDouble();
  double right = rect.right.clamp(0.0, 1.0).toDouble();
  double bottom = rect.bottom.clamp(0.0, 1.0).toDouble();

  if (right < left) {
    final double temporary = left;
    left = right;
    right = temporary;
  }

  if (bottom < top) {
    final double temporary = top;
    top = bottom;
    bottom = temporary;
  }

  if (right - left < minimumSize) {
    right = (left + minimumSize).clamp(0.0, 1.0).toDouble();
    left = (right - minimumSize).clamp(0.0, 1.0).toDouble();
  }

  if (bottom - top < minimumSize) {
    bottom = (top + minimumSize).clamp(0.0, 1.0).toDouble();
    top = (bottom - minimumSize).clamp(0.0, 1.0).toDouble();
  }

  return Rect.fromLTRB(left, top, right, bottom);
}

double resolveCropRectAspectRatio({
  required Rect cropRect,
  required double imageAspectRatio,
}) {
  final Rect safeRect = sanitizeNormalizedCropRect(cropRect);

  final double height = safeRect.height <= 0 ? 1 : safeRect.height;

  return (safeRect.width * imageAspectRatio / height)
      .clamp(0.05, 20.0)
      .toDouble();
}

Rect migrateLegacyCropRect({
  required String cropRatio,
  required double imageAspectRatio,
  required double cropScale,
  required double cropOffsetX,
  required double cropOffsetY,
}) {
  final Rect baseRect = createCenteredCropRect(
    cropRatio: cropRatio,
    imageAspectRatio: imageAspectRatio,
  );

  final double safeScale = cropScale.clamp(1.0, 3.0).toDouble();

  final double width = (baseRect.width / safeScale).clamp(0.02, 1.0).toDouble();

  final double height = (baseRect.height / safeScale)
      .clamp(0.02, 1.0)
      .toDouble();

  final double centerX =
      (baseRect.center.dx + cropOffsetX.clamp(-1.0, 1.0) * (1 - width) / 2)
          .clamp(width / 2, 1 - width / 2)
          .toDouble();

  final double centerY =
      (baseRect.center.dy + cropOffsetY.clamp(-1.0, 1.0) * (1 - height) / 2)
          .clamp(height / 2, 1 - height / 2)
          .toDouble();

  return sanitizeNormalizedCropRect(
    Rect.fromCenter(
      center: Offset(centerX, centerY),
      width: width,
      height: height,
    ),
  );
}
