import 'dart:ui';

import '../../../domain/models/edit_recipe.dart';

enum RenderLayer {
  orientedSource,
  rotation,
  crop,
  color,
  sunRay,
  lightLeak,
  vignette,
  grain,
  dust,
  scratch,
  frame,
  dateStamp,
}

const List<RenderLayer> renderLayerOrder = <RenderLayer>[
  RenderLayer.orientedSource,
  RenderLayer.rotation,
  RenderLayer.crop,
  RenderLayer.color,
  RenderLayer.sunRay,
  RenderLayer.lightLeak,
  RenderLayer.vignette,
  RenderLayer.grain,
  RenderLayer.dust,
  RenderLayer.scratch,
  RenderLayer.frame,
  RenderLayer.dateStamp,
];

class EffectRenderSpec {
  const EffectRenderSpec({required this.recipe, required this.projectId});

  final EditRecipe recipe;
  final String projectId;

  Rect cropPixels(Size imageSize) {
    final Rect result = Rect.fromLTRB(
      recipe.cropLeft.clamp(0, 1) * imageSize.width,
      recipe.cropTop.clamp(0, 1) * imageSize.height,
      recipe.cropRight.clamp(0, 1) * imageSize.width,
      recipe.cropBottom.clamp(0, 1) * imageSize.height,
    );
    return result.width > 0 && result.height > 0
        ? result
        : Offset.zero & imageSize;
  }

  Offset pixelPosition(double x, double y, Size outputSize) {
    return Offset(
      x.clamp(0, 1) * outputSize.width,
      y.clamp(0, 1) * outputSize.height,
    );
  }

  int effectSeed(String effectId, int variation) {
    return stableEffectSeed('$projectId:$effectId:$variation');
  }
}

int stableEffectSeed(String value) {
  int hash = 0x811c9dc5;
  for (final int codeUnit in value.codeUnits) {
    hash ^= codeUnit;
    hash = (hash * 0x01000193) & 0x7fffffff;
  }
  return hash;
}

Offset normalizedCenteredPosition({
  required double normalizedX,
  required double normalizedY,
  required Size outputSize,
  required Size layerSize,
  double margin = 4,
}) {
  final double maximumX = (outputSize.width - layerSize.width - margin).clamp(
    margin,
    double.infinity,
  );
  final double maximumY = (outputSize.height - layerSize.height - margin).clamp(
    margin,
    double.infinity,
  );
  return Offset(
    (normalizedX.clamp(0, 1) * outputSize.width - layerSize.width / 2).clamp(
      margin,
      maximumX,
    ),
    (normalizedY.clamp(0, 1) * outputSize.height - layerSize.height / 2).clamp(
      margin,
      maximumY,
    ),
  );
}

Offset effectVariationOffset({
  required int baseSeed,
  required String effectId,
  required int variation,
  double maximumDelta = .04,
}) {
  final int seed = stableEffectSeed('$baseSeed:$effectId:$variation');
  return Offset(
    (coordinateEffectNoise(seed, 1, 7) * 2 - 1) * maximumDelta,
    (coordinateEffectNoise(seed, 3, 11) * 2 - 1) * maximumDelta,
  );
}

double coordinateEffectNoise(int seed, int x, int y) {
  int value = (seed ^ (x * 0x1f123bb5) ^ (y * 0x5f356495)) & 0xffffffff;
  value = (value ^ (value >>> 16)) & 0xffffffff;
  value = (value * 0x045d9f3b) & 0xffffffff;
  value = (value ^ (value >>> 16)) & 0xffffffff;
  return (value & 0x7fffffff) / 0x7fffffff;
}

int proceduralGrainPointCount(double amount) {
  return (900 + amount.clamp(0, 1) * 3600).round();
}

int proceduralDustPointCount(double amount) {
  return (40 + amount.clamp(0, 1) * 260).round();
}

class EffectRgb {
  const EffectRgb(this.red, this.green, this.blue);

  final double red;
  final double green;
  final double blue;
}

abstract final class EffectColorMath {
  static List<double> brightnessMatrix(double amount) {
    final double offset = amount.clamp(-1, 1) * 255;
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

  static List<double> contrastMatrix(double amount) {
    final double factor = 1 + amount.clamp(-1, 1);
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

  static List<double> saturationMatrix(double amount) {
    final double factor = 1 + amount.clamp(-1, 1);
    const double red = .2126;
    const double green = .7152;
    const double blue = .0722;
    final double inverse = 1 - factor;
    return <double>[
      red * inverse + factor,
      green * inverse,
      blue * inverse,
      0,
      0,
      red * inverse,
      green * inverse + factor,
      blue * inverse,
      0,
      0,
      red * inverse,
      green * inverse,
      blue * inverse + factor,
      0,
      0,
      0,
      0,
      0,
      1,
      0,
    ];
  }

  static List<double> warmthMatrix(double amount) {
    final double value = amount.clamp(-1, 1);
    return <double>[
      1 + .22 * value,
      0,
      0,
      0,
      0,
      0,
      1 + .04 * value,
      0,
      0,
      0,
      0,
      0,
      1 - .28 * value,
      0,
      0,
      0,
      0,
      0,
      1,
      0,
    ];
  }

  static List<double> fadeMatrix(double amount) {
    final double value = amount.clamp(0, 1);
    final double factor = 1 - .28 * value;
    final double offset = 255 * .11 * value;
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

  static EffectRgb apply(
    EditRecipe recipe,
    double red,
    double green,
    double blue,
  ) {
    EffectRgb value = EffectRgb(red, green, blue);
    for (final List<double> matrix in <List<double>>[
      brightnessMatrix(recipe.brightness),
      contrastMatrix(recipe.contrast),
      saturationMatrix(recipe.saturation),
      warmthMatrix(recipe.warmth),
      fadeMatrix(recipe.fade),
    ]) {
      value = EffectRgb(
        value.red * matrix[0] +
            value.green * matrix[1] +
            value.blue * matrix[2] +
            matrix[4],
        value.red * matrix[5] +
            value.green * matrix[6] +
            value.blue * matrix[7] +
            matrix[9],
        value.red * matrix[10] +
            value.green * matrix[11] +
            value.blue * matrix[12] +
            matrix[14],
      );
    }
    return EffectRgb(
      value.red.clamp(0, 255),
      value.green.clamp(0, 255),
      value.blue.clamp(0, 255),
    );
  }
}
