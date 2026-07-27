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
