import 'dart:convert';
import 'dart:ui' show Rect;

import 'package:flutter_test/flutter_test.dart';

import 'package:analog_lab/domain/models/edit_recipe.dart';
import 'package:analog_lab/features/editor/domain/crop_ratio_option.dart';

void main() {
  group('Real crop system', () {
    test('kırpma oranı kimlikleri benzersizdir', () {
      final List<String> ids = builtInCropRatios
          .map((option) => option.id)
          .toList();

      expect(ids.toSet().length, ids.length);
    });

    test('serbest kırpma oran kilidi döndürmez', () {
      expect(
        resolveLockedCropAspectRatio(
          cropRatio: 'free',
          imageAspectRatio: 4 / 3,
        ),
        isNull,
      );
    });

    test('sabit oranlar doğru hesaplanır', () {
      expect(findCropRatioOption('square').ratio, closeTo(1, 0.0001));

      expect(findCropRatioOption('4_3').ratio, closeTo(4 / 3, 0.0001));

      expect(findCropRatioOption('3_4').ratio, closeTo(3 / 4, 0.0001));

      expect(findCropRatioOption('16_9').ratio, closeTo(16 / 9, 0.0001));
    });

    test('1:1 alan görüntü içine ortalanır', () {
      final Rect rect = createCenteredCropRect(
        cropRatio: 'square',
        imageAspectRatio: 4 / 3,
      );

      expect(rect.center.dx, closeTo(0.5, 0.0001));

      expect(rect.center.dy, closeTo(0.5, 0.0001));

      expect(
        resolveCropRectAspectRatio(cropRect: rect, imageAspectRatio: 4 / 3),
        closeTo(1, 0.0001),
      );
    });

    test('normalize işlemi alanı görüntü sınırında tutar', () {
      final Rect safe = sanitizeNormalizedCropRect(
        const Rect.fromLTRB(-0.4, 0.9, 1.5, 0.2),
      );

      expect(safe.left, inInclusiveRange(0.0, 1.0));

      expect(safe.top, inInclusiveRange(0.0, 1.0));

      expect(safe.right, inInclusiveRange(0.0, 1.0));

      expect(safe.bottom, inInclusiveRange(0.0, 1.0));

      expect(safe.width, greaterThan(0));

      expect(safe.height, greaterThan(0));
    });

    test('90 derece dönüşte görüntü oranı tersine döner', () {
      final double normal = resolveRotatedImageAspectRatio(
        imageWidth: 4000,
        imageHeight: 3000,
        rotationQuarterTurns: 0,
      );

      final double rotated = resolveRotatedImageAspectRatio(
        imageWidth: 4000,
        imageHeight: 3000,
        rotationQuarterTurns: 1,
      );

      expect(normal, closeTo(4 / 3, 0.0001));

      expect(rotated, closeTo(3 / 4, 0.0001));
    });

    test('gerçek kırpma koordinatları JSON içinde korunur', () {
      final EditRecipe recipe = EditRecipe.initial().copyWith(
        cropRatio: 'free',
        cropGeometryVersion: 1,
        cropLeft: 0.12,
        cropTop: 0.18,
        cropRight: 0.84,
        cropBottom: 0.76,
        rotationQuarterTurns: 3,
      );

      final EditRecipe restored = EditRecipe.fromJsonString(
        recipe.toJsonString(),
      );

      expect(restored.cropRatio, 'free');

      expect(restored.cropGeometryVersion, 1);

      expect(restored.cropLeft, closeTo(0.12, 0.0001));

      expect(restored.cropTop, closeTo(0.18, 0.0001));

      expect(restored.cropRight, closeTo(0.84, 0.0001));

      expect(restored.cropBottom, closeTo(0.76, 0.0001));

      expect(restored.rotationQuarterTurns, 3);
    });

    test('eski kırpma tarifi gerçek dikdörtgene dönüştürülebilir', () {
      final Rect migrated = migrateLegacyCropRect(
        cropRatio: 'square',
        imageAspectRatio: 4 / 3,
        cropScale: 1.5,
        cropOffsetX: 0.4,
        cropOffsetY: -0.3,
      );

      expect(migrated.left, inInclusiveRange(0.0, 1.0));

      expect(migrated.top, inInclusiveRange(0.0, 1.0));

      expect(migrated.right, inInclusiveRange(0.0, 1.0));

      expect(migrated.bottom, inInclusiveRange(0.0, 1.0));

      expect(
        resolveCropRectAspectRatio(cropRect: migrated, imageAspectRatio: 4 / 3),
        closeTo(1, 0.0001),
      );
    });

    test('eski derece tabanlı rotation alanı okunur', () {
      final Map<String, dynamic> json = EditRecipe.initial().toJson();

      json.remove('rotationQuarterTurns');

      json['rotation'] = 270;

      final EditRecipe restored = EditRecipe.fromJsonString(jsonEncode(json));

      expect(restored.rotationQuarterTurns, 3);
    });

    test('yeni kırpma alanı olmayan JSON eski geometri olarak işaretlenir', () {
      final Map<String, dynamic> json = EditRecipe.initial().toJson();

      json.remove('cropGeometryVersion');
      json.remove('cropLeft');
      json.remove('cropTop');
      json.remove('cropRight');
      json.remove('cropBottom');

      final EditRecipe restored = EditRecipe.fromJson(json);

      expect(restored.cropGeometryVersion, 0);
    });
  });
}
