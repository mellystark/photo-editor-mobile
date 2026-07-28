import 'package:flutter_test/flutter_test.dart';

import 'package:analog_lab/domain/models/edit_recipe.dart';
import 'package:analog_lab/features/editor/domain/date_stamp_style.dart';

void main() {
  group('Date stamp system', () {
    test('stil kimlikleri benzersizdir', () {
      final List<String> ids = builtInDateStampStyles
          .map((style) => style.id)
          .toList();

      expect(ids.toSet().length, ids.length);
    });

    test('varsayılan tarih stili bulunur', () {
      final DateStampStyle style = findDateStampStyle('orange_camera');

      expect(style.id, 'orange_camera');
    });

    test('bilinmeyen stil varsayılana döner', () {
      final DateStampStyle style = findDateStampStyle('olmayan_stil');

      expect(style.id, 'orange_camera');
    });

    test('tarih doğru analog biçime dönüşür', () {
      final DateTime date = DateTime(2026, 7, 27);

      expect(formatAnalogDate(date), "27 07 '26");
    });

    test('opsiyonel saat tarih metnine eklenir', () {
      final DateTime date = DateTime(2026, 7, 27, 18, 42);
      expect(formatAnalogDateTime(date, includeTime: true), "27 07 '26 18:42");
      expect(formatAnalogDateTime(date, includeTime: false), "27 07 '26");
    });

    test('manuel metin 24 karakterle sınırlanır', () {
      final String normalized = normalizeDateStampText(
        '123456789012345678901234567890',
      );

      expect(normalized.length, 24);
    });

    test('satır sonları boşluğa dönüşür', () {
      final String normalized = normalizeDateStampText('27 07\n2026');

      expect(normalized, '27 07 2026');
    });

    test('tarih ayarları JSON dönüşümünde korunur', () {
      final EditRecipe recipe = EditRecipe.initial().copyWith(
        dateEnabled: true,
        dateText: "27 07 '26",
        dateStyleId: 'red_compact',
        datePositionX: 0.25,
        datePositionY: 0.78,
      );

      final EditRecipe restored = EditRecipe.fromJsonString(
        recipe.toJsonString(),
      );

      expect(restored.dateEnabled, isTrue);

      expect(restored.dateText, "27 07 '26");

      expect(restored.dateStyleId, 'red_compact');

      expect(restored.datePositionX, closeTo(0.25, 0.0001));

      expect(restored.datePositionY, closeTo(0.78, 0.0001));
    });

    test('bütün stil değerleri geçerlidir', () {
      for (final DateStampStyle style in builtInDateStampStyles) {
        expect(style.id.trim(), isNotEmpty);

        expect(style.name.trim(), isNotEmpty);

        expect(style.fontScale, greaterThan(0));

        expect(style.horizontalPadding, greaterThanOrEqualTo(0));

        expect(style.verticalPadding, greaterThanOrEqualTo(0));

        expect(style.borderWidth, greaterThanOrEqualTo(0));
      }
    });
  });
}
