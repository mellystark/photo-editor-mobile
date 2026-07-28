import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:analog_lab/domain/models/edit_recipe.dart';
import 'package:analog_lab/features/editor/domain/effect_render_spec.dart';
import 'package:analog_lab/features/editor/presentation/widgets/photo_effect_preview.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as raster;

void main() {
  testWidgets(
    'Flutter preview ile CPU export renk fixture farkı kanal başına en fazla 2/255',
    (tester) async {
      const int width = 24;
      const int height = 18;
      final raster.Image source = raster.Image(width: width, height: height);
      for (int y = 0; y < height; y++) {
        for (int x = 0; x < width; x++) {
          source.setPixelRgba(x, y, 30 + x * 7, 20 + y * 9, 220 - x * 5, 255);
        }
      }
      final Uint8List fixture = Uint8List.fromList(raster.encodePng(source));
      final ui.Image? decodedFixture = await tester.runAsync<ui.Image>(
        () async {
          final ui.Codec codec = await ui.instantiateImageCodec(fixture);
          return (await codec.getNextFrame()).image;
        },
      );
      if (decodedFixture == null) fail('Fixture görseli çözümlenemedi.');
      final EditRecipe recipe = EditRecipe.initial().copyWith(
        brightness: .08,
        contrast: .14,
        saturation: -.12,
        warmth: .18,
        fade: .1,
      );
      final GlobalKey boundaryKey = GlobalKey();

      await tester.pumpWidget(
        MaterialApp(
          home: Center(
            child: RepaintBoundary(
              key: boundaryKey,
              child: SizedBox(
                width: width.toDouble(),
                height: height.toDouble(),
                child: PhotoEffectLayer(
                  recipe: recipe,
                  grainSeed: 42,
                  child: RawImage(
                    image: decodedFixture,
                    width: width.toDouble(),
                    height: height.toDouble(),
                    fit: BoxFit.fill,
                    filterQuality: FilterQuality.none,
                  ),
                ),
              ),
            ),
          ),
        ),
      );
      await tester.pump();

      final RenderObject? renderObject = boundaryKey.currentContext
          ?.findRenderObject();
      if (renderObject is! RenderRepaintBoundary) {
        fail('Preview repaint boundary oluşturulamadı.');
      }
      final RenderRepaintBoundary boundary = renderObject;
      final Uint8List? previewBytes = await tester.runAsync<Uint8List>(
        () async {
          final ui.Image preview = await boundary.toImage(pixelRatio: 1);
          final ByteData? data = await preview.toByteData(
            format: ui.ImageByteFormat.rawRgba,
          );
          if (data == null) throw StateError('Preview pikselleri okunamadı.');
          return data.buffer.asUint8List();
        },
      );
      if (previewBytes == null) fail('Preview pikselleri okunamadı.');

      int totalDifference = 0;
      int maximumDifference = 0;
      int channelCount = 0;
      for (int y = 0; y < height; y++) {
        for (int x = 0; x < width; x++) {
          final raster.Pixel pixel = source.getPixel(x, y);
          final EffectRgb expected = EffectColorMath.apply(
            recipe,
            pixel.r.toDouble(),
            pixel.g.toDouble(),
            pixel.b.toDouble(),
          );
          final int offset = (y * width + x) * 4;
          final List<int> differences = <int>[
            (previewBytes[offset] - expected.red.round()).abs(),
            (previewBytes[offset + 1] - expected.green.round()).abs(),
            (previewBytes[offset + 2] - expected.blue.round()).abs(),
          ];
          for (final int difference in differences) {
            totalDifference += difference;
            maximumDifference = difference > maximumDifference
                ? difference
                : maximumDifference;
            channelCount++;
          }
        }
      }

      final double meanDifference = totalDifference / channelCount;
      expect(
        maximumDifference,
        lessThanOrEqualTo(2),
        reason:
            'Beş ardışık GPU renk filtresinin 8-bit ara yuvarlamaları nedeniyle '
            'kanal başına en fazla 2/255 tolerans kullanılır.',
      );
      expect(
        meanDifference,
        lessThanOrEqualTo(.6),
        reason: 'Ortalama hata 8-bit kanal aralığının %0,24’ünden küçüktür.',
      );
    },
  );
}
