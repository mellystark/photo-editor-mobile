import 'dart:io';

import 'package:analog_lab/app/theme.dart';
import 'package:analog_lab/data/database/app_database.dart';
import 'package:analog_lab/data/database/database_provider.dart';
import 'package:analog_lab/data/repositories/preset_repository.dart';
import 'package:analog_lab/data/repositories/project_repository.dart';
import 'package:analog_lab/data/services/photo_import_service.dart';
import 'package:analog_lab/domain/models/edit_recipe.dart';
import 'package:analog_lab/domain/models/imported_photo.dart';
import 'package:analog_lab/domain/models/vintage_preset.dart';
import 'package:analog_lab/features/editor/domain/effect_render_spec.dart';
import 'package:analog_lab/features/editor/presentation/widgets/photo_effect_preview.dart';
import 'package:analog_lab/features/export/application/export_service.dart';
import 'package:analog_lab/features/export/domain/export_models.dart';
import 'package:analog_lab/features/export/presentation/export_page.dart';
import 'package:analog_lab/features/home/presentation/home_page.dart';
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('editor efekt golden matrisi deterministiktir', (tester) async {
    final EditRecipe base = EditRecipe.initial();
    final List<(String, EditRecipe)> cases = [
      ('editor_original', base),
      ('editor_preset', builtInVintagePresets[2].applyTo(base)),
      (
        'editor_light_sun',
        base.copyWith(
          lightLeakId: 'orange_right',
          lightLeakOpacity: .7,
          lightLeakScale: 1.2,
          sunRayId: 'morning_light',
          sunRayOpacity: .55,
          sunRayVariation: 4,
        ),
      ),
      (
        'editor_dust_scratch',
        base.copyWith(
          grainAmount: .3,
          dustId: 'dense_dust',
          dustOpacity: .55,
          dustVariation: 7,
          scratchId: 'old_film',
          scratchOpacity: .45,
          scratchVariation: 9,
        ),
      ),
      (
        'editor_frame_date',
        base.copyWith(
          frameId: 'white_polaroid',
          frameOpacity: 1,
          dateEnabled: true,
          dateText: "27 07 '26 18:42",
          dateIncludeTime: true,
        ),
      ),
    ];

    for (final (String name, EditRecipe recipe) in cases) {
      await _setSurface(tester, const Size(320, 420));
      await tester.pumpWidget(
        _GoldenFrame(
          child: SizedBox(
            width: 240,
            height: 320,
            child: PhotoEffectLayer(
              recipe: recipe,
              grainSeed: stableEffectSeed('golden-project'),
              child: const CustomPaint(painter: _FixturePainter()),
            ),
          ),
        ),
      );
      await tester.pump();
      await expectLater(
        find.byKey(_goldenKey),
        matchesGoldenFile('goldens/$name.png'),
      );
    }
  });

  testWidgets('crop overlay golden deterministiktir', (tester) async {
    await _setSurface(tester, const Size(360, 520));
    await tester.pumpWidget(
      _GoldenFrame(
        child: SizedBox(
          width: 300,
          height: 400,
          child: Stack(
            fit: StackFit.expand,
            children: const [
              CustomPaint(painter: _FixturePainter()),
              CustomPaint(
                painter: NormalizedCropOverlayPainter(
                  imageRect: Rect.fromLTWH(20, 20, 260, 360),
                  cropRect: Rect.fromLTWH(65, 80, 190, 260),
                ),
              ),
            ],
          ),
        ),
      ),
    );
    await tester.pump();
    await expectLater(
      find.byKey(_goldenKey),
      matchesGoldenFile('goldens/editor_crop_overlay.png'),
    );
  });

  testWidgets('export success golden deterministiktir', (tester) async {
    await _setSurface(tester, const Size(390, 760));
    await tester.pumpWidget(
      const _GoldenFrame(
        child: ExportResultPage(
          result: ExportResult(
            filePath: '/cache/AnalogLab_20260727_184209.jpg',
            displayName: 'AnalogLab_20260727_184209.jpg',
            format: ExportFormat.jpeg,
            width: 4096,
            height: 3072,
          ),
          service: ExportService(),
        ),
      ),
    );
    await tester.pump();
    await expectLater(
      find.byKey(_goldenKey),
      matchesGoldenFile('goldens/export_success.png'),
    );
  });

  testWidgets('home ve küçük ekran goldenları deterministiktir', (
    tester,
  ) async {
    final AppDatabase database = AppDatabase(NativeDatabase.memory());
    final Directory temporary = Directory.systemTemp.createTempSync(
      'analog_lab_golden_home_',
    );
    addTearDown(() async {
      await database.close();
      if (await temporary.exists()) await temporary.delete(recursive: true);
    });
    final ProviderScope home = ProviderScope(
      overrides: [
        appDatabaseProvider.overrideWithValue(database),
        photoImportServiceProvider.overrideWithValue(
          _GoldenPhotoImportService(
            Directory(p.join(temporary.path, 'projects')),
          ),
        ),
        draftCountProvider.overrideWith((_) => Stream.value(0)),
        draftsProvider.overrideWith((_) => Stream.value(const <Project>[])),
        customPresetsProvider.overrideWith(
          (_) => Stream.value(const <Preset>[]),
        ),
      ],
      child: const HomePage(),
    );

    await _setSurface(tester, const Size(420, 920));
    await tester.pumpWidget(_GoldenFrame(child: home));
    await tester.pump();
    await tester.pump();
    await expectLater(
      find.byKey(_goldenKey),
      matchesGoldenFile('goldens/home.png'),
    );

    await _setSurface(tester, const Size(320, 568));
    await tester.pumpWidget(_GoldenFrame(child: home));
    await tester.pump();
    await expectLater(
      find.byKey(_goldenKey),
      matchesGoldenFile('goldens/home_small.png'),
    );
  });
}

const Key _goldenKey = Key('golden-boundary');

class _GoldenFrame extends StatelessWidget {
  const _GoldenFrame({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      home: RepaintBoundary(
        key: _goldenKey,
        child: Scaffold(
          body: SafeArea(child: Center(child: child)),
        ),
      ),
    );
  }
}

Future<void> _setSurface(WidgetTester tester, Size size) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
}

class _FixturePainter extends CustomPainter {
  const _FixturePainter();

  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawRect(
      Offset.zero & size,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF2B1950), Color(0xFFC46B42), Color(0xFFF3D59A)],
        ).createShader(Offset.zero & size),
    );
    canvas.drawCircle(
      Offset(size.width * .72, size.height * .28),
      size.shortestSide * .18,
      Paint()..color = const Color(0x99FFE6A8),
    );
    canvas.drawRect(
      Rect.fromLTWH(
        size.width * .12,
        size.height * .55,
        size.width * .48,
        size.height * .3,
      ),
      Paint()..color = const Color(0xAA183B38),
    );
  }

  @override
  bool shouldRepaint(_FixturePainter oldDelegate) => false;
}

class _GoldenPhotoImportService extends PhotoImportService {
  _GoldenPhotoImportService(this.root);

  final Directory root;

  @override
  Future<Directory> projectRootDirectory() async => root;

  @override
  Future<ImportedPhoto?> recoverLostPhoto() async => null;
}
