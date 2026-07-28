import 'dart:ui';

import 'package:analog_lab/domain/models/edit_recipe.dart';
import 'package:analog_lab/features/editor/application/edit_history_state.dart';
import 'package:analog_lab/features/editor/domain/effect_render_spec.dart';
import 'package:analog_lab/features/editor/domain/procedural_effect_style.dart';
import 'package:analog_lab/features/export/domain/export_models.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('Export domain', () {
    test('katman sırası sabittir ve tarih çerçeveden sonradır', () {
      expect(renderLayerOrder, <RenderLayer>[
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
      ]);
      expect(
        renderLayerOrder.indexOf(RenderLayer.dateStamp),
        greaterThan(renderLayerOrder.indexOf(RenderLayer.frame)),
      );
    });

    test('kalite seçenekleri açık boyut ve JPEG kalitesi taşır', () {
      expect(ExportQuality.standard.maxLongEdge, 2048);
      expect(ExportQuality.high.maxLongEdge, 4096);
      expect(ExportQuality.high.jpegQuality, 92);
      expect(ExportQuality.original.maxLongEdge, isNull);
      expect(const ExportOptions().preserveCaptureDate, isTrue);
      expect(const ExportOptions().removeLocationMetadata, isTrue);
    });

    test('dosya adı format uzantısını kullanır', () {
      final DateTime date = DateTime(2026, 7, 27, 18, 42, 9);
      expect(
        createExportFileName(date, ExportFormat.jpeg),
        'AnalogLab_20260727_184209.jpg',
      );
      expect(
        createExportFileName(date, ExportFormat.png),
        'AnalogLab_20260727_184209.png',
      );
    });

    test('iptal callback yalnız bir kez çalışır ve detach edilebilir', () {
      final ExportCancellationToken token = ExportCancellationToken();
      int calls = 0;
      token.attach(() => calls++);
      token.cancel();
      token.cancel();
      expect(token.isCancelled, isTrue);
      expect(calls, 1);

      final ExportCancellationToken detached = ExportCancellationToken();
      detached.attach(() => calls++);
      detached.detach();
      detached.cancel();
      expect(calls, 1);
    });

    test('108 MP standart plan hedef decode boyutunu sınırlar', () {
      final ExportMemoryPlan plan = ExportMemoryPlan.calculate(
        sourceWidth: 12000,
        sourceHeight: 9000,
        cropWidth: 1,
        cropHeight: 1,
        quality: ExportQuality.standard,
      );
      expect(plan.outputWidth, 2048);
      expect(plan.outputHeight, 1536);
      expect(plan.tileCount, greaterThan(1));
    });

    test('düşük bellek bütçesi küçük tile seçer', () {
      final ExportMemoryPlan plan = ExportMemoryPlan.calculate(
        sourceWidth: 8000,
        sourceHeight: 6000,
        cropWidth: .5,
        cropHeight: .5,
        quality: ExportQuality.original,
        memoryBudgetBytes: 96 * 1024 * 1024,
      );
      expect(plan.tileSize, 512);
      expect(plan.estimatedWorkingBytes, lessThan(16 * 1024 * 1024));
      expect(plan.estimatedRawSurfaceBytes, 4000 * 3000 * 4);
    });

    test('quarter-turn plan çıktı eksenlerini doğru değiştirir', () {
      final ExportMemoryPlan plan = ExportMemoryPlan.calculate(
        sourceWidth: 12000,
        sourceHeight: 9000,
        cropWidth: .5,
        cropHeight: .25,
        quality: ExportQuality.original,
        quarterTurns: 1,
      );
      expect(plan.outputWidth, 4500);
      expect(plan.outputHeight, 3000);
    });

    test('tile planı çıktıyı boşluksuz ve taşmadan kaplar', () {
      final ExportMemoryPlan plan = ExportMemoryPlan.calculate(
        sourceWidth: 4033,
        sourceHeight: 3025,
        cropWidth: 1,
        cropHeight: 1,
        quality: ExportQuality.original,
        memoryBudgetBytes: 48 * 1024 * 1024,
      );
      final List<ExportTile> tiles = plan.tiles.toList();
      expect(tiles, hasLength(plan.tileCount));
      expect(tiles.first.left, 0);
      expect(tiles.first.top, 0);
      expect(tiles.last.right, plan.outputWidth);
      expect(tiles.last.bottom, plan.outputHeight);
      expect(
        tiles.fold<int>(0, (sum, tile) => sum + tile.width * tile.height),
        plan.outputWidth * plan.outputHeight,
      );
      expect(tiles.every((tile) => tile.width <= plan.tileSize), isTrue);
      expect(tiles.every((tile) => tile.height <= plan.tileSize), isTrue);
    });

    test('döndürülmüş crop kaynak normalize rectine geri eşlenir', () {
      final NormalizedExportRect clockwise = mapOrientedRectToSource(
        left: .1,
        top: .2,
        right: .6,
        bottom: .8,
        quarterTurns: 1,
      );
      expect(clockwise.left, closeTo(.2, 1e-9));
      expect(clockwise.top, closeTo(.4, 1e-9));
      expect(clockwise.right, closeTo(.8, 1e-9));
      expect(clockwise.bottom, closeTo(.9, 1e-9));

      final NormalizedExportRect counterClockwise = mapOrientedRectToSource(
        left: .1,
        top: .2,
        right: .6,
        bottom: .8,
        quarterTurns: 3,
      );
      expect(counterClockwise.left, closeTo(.2, 1e-9));
      expect(counterClockwise.top, closeTo(.1, 1e-9));
      expect(counterClockwise.right, closeTo(.8, 1e-9));
      expect(counterClockwise.bottom, closeTo(.6, 1e-9));
    });
  });

  group('Edit history', () {
    test('undo ve redo doğru tarifi geri yükler', () {
      final EditRecipe initial = EditRecipe.initial();
      final EditRecipe changed = initial.copyWith(brightness: 0.4);
      final EditHistoryState history = EditHistoryState.initial(
        initial,
      ).commit(changed);

      expect(history.canUndo, isTrue);
      final EditHistoryState undone = history.undo();
      expect(undone.current.brightness, 0);
      expect(undone.canRedo, isTrue);
      expect(undone.redo().current.brightness, 0.4);
    });

    test('undo sonrası yeni değişiklik redo stackini temizler', () {
      final EditRecipe initial = EditRecipe.initial();
      final EditHistoryState undone = EditHistoryState.initial(
        initial,
      ).commit(initial.copyWith(brightness: 0.2)).undo();
      final EditHistoryState changed = undone.commit(
        initial.copyWith(contrast: 0.3),
      );
      expect(changed.canRedo, isFalse);
    });

    test('geçmiş en fazla 50 adım saklar', () {
      EditHistoryState history = EditHistoryState.initial(EditRecipe.initial());
      for (int index = 0; index < 75; index++) {
        history = history.commit(
          history.current.copyWith(brightness: (index + 1) / 100),
        );
      }
      expect(history.undoStack, hasLength(EditHistoryState.maximumEntries));
    });

    test('100 ara slider değeri tek transaction kaydı üretir', () {
      final EditRecipe initial = EditRecipe.initial();
      EditHistoryState history = EditHistoryState.initial(initial);
      for (int index = 0; index < 100; index++) {
        history = history.replaceCurrent(
          initial.copyWith(brightness: (index + 1) / 100),
        );
      }
      final EditRecipe finalValue = history.current;
      history = history.replaceCurrent(initial).commit(finalValue);
      expect(history.undoStack, hasLength(1));
      expect(history.current.brightness, 1);
    });
  });

  group('Effect render spec', () {
    test('normalize konum çözünürlükten bağımsız ölçeklenir', () {
      final EffectRenderSpec spec = EffectRenderSpec(
        recipe: EditRecipe.initial(),
        projectId: 'project',
      );
      expect(
        spec.pixelPosition(0.25, 0.75, const Size(400, 200)),
        const Offset(100, 150),
      );
      expect(
        spec.pixelPosition(0.25, 0.75, const Size(4000, 2000)),
        const Offset(1000, 1500),
      );
    });

    test('katman konumu merkezlenir ve çıktı sınırında kalır', () {
      expect(
        normalizedCenteredPosition(
          normalizedX: .5,
          normalizedY: .5,
          outputSize: const Size(400, 200),
          layerSize: const Size(100, 40),
        ),
        const Offset(150, 80),
      );
      expect(
        normalizedCenteredPosition(
          normalizedX: 1,
          normalizedY: 1,
          outputSize: const Size(400, 200),
          layerSize: const Size(100, 40),
        ),
        const Offset(296, 156),
      );
    });

    test('effect seed aynı girdide deterministiktir', () {
      final EffectRenderSpec spec = EffectRenderSpec(
        recipe: EditRecipe.initial(),
        projectId: 'project',
      );
      expect(spec.effectSeed('dust', 2), spec.effectSeed('dust', 2));
      expect(spec.effectSeed('dust', 2), isNot(spec.effectSeed('dust', 3)));
    });

    test('prosedürel koordinat hash çözünürlükten bağımsız ve sabittir', () {
      final int seed = stableEffectSeed('project:dust:4');
      expect(
        coordinateEffectNoise(seed, 12, 29),
        closeTo(0.16571577832368936, 1e-12),
      );
      expect(proceduralDustPointCount(0), 40);
      expect(proceduralDustPointCount(1), 300);
      expect(proceduralGrainPointCount(0), 900);
      expect(proceduralGrainPointCount(1), 4500);
    });

    test('efekt varyasyonları JSON roundtrip içinde korunur', () {
      final EditRecipe recipe = EditRecipe.initial().copyWith(
        dustVariation: 4,
        scratchVariation: 9,
        sunRayVariation: 12,
        dateIncludeTime: true,
      );
      final EditRecipe decoded = EditRecipe.fromJsonString(
        recipe.toJsonString(),
      );
      expect(decoded.dustVariation, 4);
      expect(decoded.scratchVariation, 9);
      expect(decoded.sunRayVariation, 12);
      expect(decoded.dateIncludeTime, isTrue);
    });

    test('ortak preview/export renk matematiği fixture pikselini eşler', () {
      final EditRecipe recipe = EditRecipe.initial().copyWith(
        brightness: .1,
        contrast: .2,
        saturation: .3,
        warmth: .4,
        fade: .2,
      );
      final EffectRgb pixel = EffectColorMath.apply(recipe, 100, 150, 200);
      expect(pixel.red, closeTo(118.10, .12));
      expect(pixel.green, closeTo(185.47, .12));
      expect(pixel.blue, closeTo(228.20, .12));
    });
  });

  group('Procedural effect catalogs', () {
    test('her efekt en az altı benzersiz stil içerir', () {
      for (final styles in [dustStyles, scratchStyles, sunRayStyles]) {
        expect(styles.length, greaterThanOrEqualTo(6));
        expect(
          styles.map((style) => style.id).toSet(),
          hasLength(styles.length),
        );
      }
    });

    test('stil varsayılanları güvenli aralıktadır', () {
      for (final style in [...dustStyles, ...scratchStyles, ...sunRayStyles]) {
        expect(style.defaultOpacity, inInclusiveRange(0, 1));
        expect(style.defaultScale, inInclusiveRange(.25, 4));
        expect(style.defaultX, inInclusiveRange(0, 1));
        expect(style.defaultY, inInclusiveRange(0, 1));
      }
    });
  });
}
