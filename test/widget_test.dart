import 'package:flutter_test/flutter_test.dart';

import 'package:analog_lab/domain/models/edit_recipe.dart';
import 'package:analog_lab/domain/models/vintage_preset.dart';

void main() {
  group('Built-in vintage presets', () {
    test('preset kimlikleri benzersizdir', () {
      final List<String> ids = builtInVintagePresets
          .map((preset) => preset.id)
          .whereType<String>()
          .toList();

      expect(ids.toSet().length, ids.length);
    });

    test('ilk seçenek Orijinal presetidir', () {
      final VintagePreset firstPreset = builtInVintagePresets.first;

      expect(firstPreset.id, isNull);
      expect(firstPreset.name, 'Orijinal');
      expect(firstPreset.brightness, 0);
      expect(firstPreset.contrast, 0);
      expect(firstPreset.saturation, 0);
      expect(firstPreset.warmth, 0);
      expect(firstPreset.fade, 0);
      expect(firstPreset.grainAmount, 0);
      expect(firstPreset.vignetteAmount, 0);
    });

    test('bütün preset değerleri geçerli aralıktadır', () {
      for (final VintagePreset preset in builtInVintagePresets) {
        expect(
          preset.brightness,
          inInclusiveRange(-1.0, 1.0),
          reason: '${preset.name} brightness geçersiz.',
        );

        expect(
          preset.contrast,
          inInclusiveRange(-1.0, 1.0),
          reason: '${preset.name} contrast geçersiz.',
        );

        expect(
          preset.saturation,
          inInclusiveRange(-1.0, 1.0),
          reason: '${preset.name} saturation geçersiz.',
        );

        expect(
          preset.warmth,
          inInclusiveRange(-1.0, 1.0),
          reason: '${preset.name} warmth geçersiz.',
        );

        expect(
          preset.fade,
          inInclusiveRange(0.0, 1.0),
          reason: '${preset.name} fade geçersiz.',
        );

        expect(
          preset.grainAmount,
          inInclusiveRange(0.0, 1.0),
          reason: '${preset.name} grain geçersiz.',
        );

        expect(
          preset.vignetteAmount,
          inInclusiveRange(0.0, 1.0),
          reason: '${preset.name} vignette geçersiz.',
        );
      }
    });

    test('preset bağımsız alanları korur', () {
      final EditRecipe initialRecipe = EditRecipe.initial().copyWith(
        dateEnabled: true,
        dateText: '26 07 26',
        frameId: 'polaroid_white',
        lightLeakId: 'red_left',
      );

      final VintagePreset preset = builtInVintagePresets.firstWhere(
        (item) => item.id == 'summer_98',
      );

      final EditRecipe result = preset.applyTo(initialRecipe);

      expect(result.presetId, 'summer_98');

      expect(result.grainAmount, preset.grainAmount);

      expect(result.vignetteAmount, preset.vignetteAmount);

      expect(result.dateEnabled, isTrue);
      expect(result.dateText, '26 07 26');

      expect(result.frameId, 'polaroid_white');

      expect(result.lightLeakId, 'red_left');
    });

    test('preset bilgisi JSON dönüşümünde korunur', () {
      final VintagePreset preset = builtInVintagePresets.firstWhere(
        (item) => item.id == 'faded_memory',
      );

      final EditRecipe recipe = preset.applyTo(EditRecipe.initial());

      final String json = recipe.toJsonString();

      final EditRecipe restored = EditRecipe.fromJsonString(json);

      expect(restored.presetId, 'faded_memory');

      expect(restored.brightness, closeTo(preset.brightness, 0.0001));

      expect(restored.contrast, closeTo(preset.contrast, 0.0001));

      expect(restored.saturation, closeTo(preset.saturation, 0.0001));

      expect(restored.warmth, closeTo(preset.warmth, 0.0001));

      expect(restored.fade, closeTo(preset.fade, 0.0001));

      expect(restored.grainAmount, closeTo(preset.grainAmount, 0.0001));

      expect(restored.vignetteAmount, closeTo(preset.vignetteAmount, 0.0001));
    });
  });
}
