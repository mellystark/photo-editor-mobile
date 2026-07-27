import 'package:analog_lab/domain/models/edit_recipe.dart';
import 'package:analog_lab/features/editor/application/edit_history_state.dart';
import 'package:analog_lab/features/export/domain/export_models.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('Export domain', () {
    test('katman sırası sabittir ve tarih çerçeveden sonradır', () {
      expect(exportLayerOrder, <String>[
        'geometry',
        'color',
        'lightLeak',
        'sunRay',
        'vignette',
        'grain',
        'dustScratch',
        'frame',
        'dateTime',
      ]);
      expect(
        exportLayerOrder.indexOf('dateTime'),
        greaterThan(exportLayerOrder.indexOf('frame')),
      );
    });

    test('kalite seçenekleri açık boyut ve JPEG kalitesi taşır', () {
      expect(ExportQuality.standard.maxLongEdge, 2048);
      expect(ExportQuality.high.maxLongEdge, 4096);
      expect(ExportQuality.high.jpegQuality, 92);
      expect(ExportQuality.original.maxLongEdge, isNull);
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
  });
}
