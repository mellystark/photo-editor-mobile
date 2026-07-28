import 'dart:io';
import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:image/image.dart' as img;
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

import '../../../domain/models/edit_recipe.dart';
import '../../editor/domain/effect_render_spec.dart';
import '../domain/export_models.dart';

class ExportException implements Exception {
  const ExportException(this.message);

  final String message;

  @override
  String toString() => message;
}

class ExportService {
  const ExportService();

  static const MethodChannel _channel = MethodChannel('analog_lab/media');

  Future<ExportResult> renderAndSave({
    required String originalPath,
    required String projectId,
    required EditRecipe recipe,
    required ExportOptions options,
    ValueChanged<ExportState>? onStateChanged,
    ExportCancellationToken? cancellationToken,
  }) async {
    final File source = File(originalPath);
    if (!await source.exists()) {
      throw const ExportException(
        'Kaynak fotoğraf bulunamadı. Taslağı yeniden oluşturmayı deneyin.',
      );
    }

    onStateChanged?.call(
      const ExportState(stage: ExportStage.preparing, progress: 0.08),
    );

    final Directory temporaryDirectory = await getTemporaryDirectory();
    final String displayName = createExportFileName(
      DateTime.now(),
      options.format,
    );
    final String outputPath = p.join(temporaryDirectory.path, displayName);
    final String temporaryPath = '$outputPath.tmp';
    String? preparedSourcePath;

    try {
      await _deleteIfExists(temporaryPath);
      _throwIfCancelled(cancellationToken);
      final int availableBytes =
          await _channel.invokeMethod<int>('availableBytes') ?? 0;
      final int sourceBytes = await source.length();
      if (availableBytes > 0 &&
          availableBytes < sourceBytes * 2 + 64 * 1024 * 1024) {
        throw const ExportException(
          'Cihazda dışa aktarma için yeterli boş alan yok.',
        );
      }
      onStateChanged?.call(
        const ExportState(stage: ExportStage.rendering, progress: 0.2),
      );
      String renderSourcePath = source.path;
      Map<String, dynamic> renderRecipe = recipe.toJson();
      if (Platform.isAndroid && options.quality.maxLongEdge != null) {
        final String requestId =
            '${DateTime.now().microsecondsSinceEpoch}_${projectId.hashCode}';
        cancellationToken?.attach(() {
          _channel.invokeMethod<void>('cancelExport', <String, Object>{
            'requestId': requestId,
          });
        });
        late final _PreparedExportSource prepared;
        try {
          prepared = await _prepareAndroidSource(
            sourcePath: source.path,
            recipe: recipe,
            maxLongEdge: options.quality.maxLongEdge!,
            requestId: requestId,
          );
        } finally {
          cancellationToken?.detach();
        }
        preparedSourcePath = prepared.path;
        renderSourcePath = prepared.path;
        renderRecipe = <String, dynamic>{
          ...renderRecipe,
          'rotationQuarterTurns': 0,
          'cropRatio': 'original',
          'cropScale': 1.0,
          'cropOffsetX': 0.0,
          'cropOffsetY': 0.0,
          'cropGeometryVersion': 1,
          'cropLeft': 0.0,
          'cropTop': 0.0,
          'cropRight': 1.0,
          'cropBottom': 1.0,
        };
      }
      _throwIfCancelled(cancellationToken);
      final Map<String, Object> rendered =
          await compute<Map<String, Object>, Map<String, Object>>(
            _renderExport,
            <String, Object>{
              'sourcePath': renderSourcePath,
              'outputPath': temporaryPath,
              'recipe': renderRecipe,
              'projectId': projectId,
              'format': options.format.name,
              'maxLongEdge': options.quality.maxLongEdge ?? 0,
              'jpegQuality': options.quality.jpegQuality,
            },
          );
      if (preparedSourcePath != null) {
        await _deleteIfExists(preparedSourcePath);
        preparedSourcePath = null;
      }
      _throwIfCancelled(cancellationToken);
      await File(temporaryPath).rename(outputPath);
      if (options.format == ExportFormat.jpeg) {
        await _channel
            .invokeMethod<void>('applyExportMetadata', <String, Object>{
              'sourcePath': source.path,
              'outputPath': outputPath,
              'preserveCaptureDate': options.preserveCaptureDate,
              'removeLocationMetadata': options.removeLocationMetadata,
            });
      }

      onStateChanged?.call(
        const ExportState(stage: ExportStage.saving, progress: 0.86),
      );
      final String? galleryUri = await _channel
          .invokeMethod<String>('saveToGallery', <String, Object>{
            'path': outputPath,
            'displayName': displayName,
            'mimeType': options.format.mimeType,
          });
      _throwIfCancelled(cancellationToken);

      final ExportResult result = ExportResult(
        filePath: outputPath,
        displayName: displayName,
        format: options.format,
        width: rendered['width']! as int,
        height: rendered['height']! as int,
        galleryUri: galleryUri,
      );
      onStateChanged?.call(
        ExportState(stage: ExportStage.completed, progress: 1, result: result),
      );
      return result;
    } on PlatformException catch (error, stackTrace) {
      await _deleteIfExists(temporaryPath);
      if (preparedSourcePath != null) {
        await _deleteIfExists(preparedSourcePath);
      }
      debugPrint('Galeriye kaydetme hatası: $error');
      debugPrintStack(stackTrace: stackTrace);
      throw ExportException(
        error.code == 'OUT_OF_MEMORY'
            ? 'Fotoğraf bu cihazın bellek sınırını aşıyor. Daha düşük kaliteyi deneyin.'
            : error.code == 'DECODE_ERROR'
            ? 'Fotoğraf dosyası bozuk veya desteklenmeyen bir biçimde.'
            : error.code == 'CANCELLED'
            ? 'Dışa aktarma iptal edildi.'
            : error.code == 'METADATA_ERROR'
            ? 'Fotoğrafın metadata tercihleri uygulanamadı.'
            : error.code == 'NO_SPACE'
            ? 'Cihazda fotoğrafı kaydetmek için yeterli boş alan yok.'
            : error.code == 'PERMISSION_DENIED'
            ? 'Galeri izni reddedildi. Android ayarlarından izin verip tekrar deneyin.'
            : 'Fotoğraf galeriye kaydedilemedi. Depolama alanını kontrol edin.',
      );
    } on ExportException {
      await _deleteIfExists(temporaryPath);
      if (preparedSourcePath != null) {
        await _deleteIfExists(preparedSourcePath);
      }
      rethrow;
    } catch (error, stackTrace) {
      await _deleteIfExists(temporaryPath);
      if (preparedSourcePath != null) {
        await _deleteIfExists(preparedSourcePath);
      }
      debugPrint('Dışa aktarma hatası: $error');
      debugPrintStack(stackTrace: stackTrace);
      throw const ExportException(
        'Fotoğraf dışa aktarılamadı. Dosyanın bozuk olmadığını ve cihazda '
        'yeterli boş alan bulunduğunu kontrol edin.',
      );
    }
  }

  Future<_PreparedExportSource> _prepareAndroidSource({
    required String sourcePath,
    required EditRecipe recipe,
    required int maxLongEdge,
    required String requestId,
  }) async {
    final Object? response = await _channel
        .invokeMethod<Object?>('prepareExportSource', <String, Object>{
          'sourcePath': sourcePath,
          'requestId': requestId,
          'maxLongEdge': maxLongEdge,
          'quarterTurns': recipe.rotationQuarterTurns,
          'cropLeft': recipe.cropLeft,
          'cropTop': recipe.cropTop,
          'cropRight': recipe.cropRight,
          'cropBottom': recipe.cropBottom,
        });
    return switch (response) {
      <Object?, Object?>{
        'path': final String path,
        'width': final int width,
        'height': final int height,
        'sampleSize': final int sampleSize,
      } =>
        _PreparedExportSource(
          path: path,
          width: width,
          height: height,
          sampleSize: sampleSize,
        ),
      _ => throw const ExportException(
        'Android görüntü hazırlayıcı geçersiz bir sonuç döndürdü.',
      ),
    };
  }

  Future<void> share(ExportResult result) {
    return _channel.invokeMethod<void>('share', <String, Object>{
      'path': result.filePath,
      'mimeType': result.format.mimeType,
    });
  }

  Future<void> openGallery(ExportResult result) {
    return _channel.invokeMethod<void>('openGallery', <String, Object>{
      if (result.galleryUri != null) 'uri': result.galleryUri!,
      'mimeType': result.format.mimeType,
    });
  }

  Future<void> openAppSettings() {
    return _channel.invokeMethod<void>('openAppSettings');
  }
}

class _PreparedExportSource {
  const _PreparedExportSource({
    required this.path,
    required this.width,
    required this.height,
    required this.sampleSize,
  });

  final String path;
  final int width;
  final int height;
  final int sampleSize;
}

Future<void> _deleteIfExists(String path) async {
  final File file = File(path);
  if (await file.exists()) {
    await file.delete();
  }
}

void _throwIfCancelled(ExportCancellationToken? token) {
  if (token?.isCancelled ?? false) {
    throw const ExportException('Dışa aktarma iptal edildi.');
  }
}

Future<Map<String, Object>> _renderExport(Map<String, Object> arguments) async {
  final Uint8List bytes = await File(
    arguments['sourcePath']! as String,
  ).readAsBytes();
  final img.Image? decodedImage = img.decodeImage(bytes);
  if (decodedImage == null) {
    throw const ExportException('Fotoğraf dosyası çözümlenemedi.');
  }

  img.Image image = img.bakeOrientation(decodedImage);
  final EditRecipe recipe = EditRecipe.fromJson(
    Map<String, dynamic>.from(arguments['recipe']! as Map),
  );

  for (int turn = 0; turn < recipe.rotationQuarterTurns; turn++) {
    image = img.copyRotate(image, angle: 90);
  }

  final int left = (recipe.cropLeft * image.width).floor().clamp(
    0,
    image.width - 1,
  );
  final int top = (recipe.cropTop * image.height).floor().clamp(
    0,
    image.height - 1,
  );
  final int right = (recipe.cropRight * image.width).ceil().clamp(
    left + 1,
    image.width,
  );
  final int bottom = (recipe.cropBottom * image.height).ceil().clamp(
    top + 1,
    image.height,
  );
  image = img.copyCrop(
    image,
    x: left,
    y: top,
    width: right - left,
    height: bottom - top,
  );

  final int maxLongEdge = arguments['maxLongEdge']! as int;
  if (maxLongEdge > 0 && math.max(image.width, image.height) > maxLongEdge) {
    image = image.width >= image.height
        ? img.copyResize(image, width: maxLongEdge)
        : img.copyResize(image, height: maxLongEdge);
  }

  _applyColor(image, recipe);
  _applySunRay(image, recipe, arguments['projectId']! as String);
  _applyLightLeak(image, recipe);
  _applyVignette(image, recipe.vignetteAmount);
  _applyGrain(image, recipe.grainAmount, arguments['projectId']! as String);
  _applyDustAndScratch(image, recipe, arguments['projectId']! as String);
  _applyFrame(image, recipe);
  _applyDate(image, recipe);

  final bool png = arguments['format'] == ExportFormat.png.name;
  final List<int> encoded = png
      ? img.encodePng(image)
      : img.encodeJpg(image, quality: arguments['jpegQuality']! as int);
  await File(
    arguments['outputPath']! as String,
  ).writeAsBytes(encoded, flush: true);

  return <String, Object>{'width': image.width, 'height': image.height};
}

void _applyColor(img.Image image, EditRecipe recipe) {
  for (final img.Pixel pixel in image) {
    final EffectRgb color = EffectColorMath.apply(
      recipe,
      pixel.r.toDouble(),
      pixel.g.toDouble(),
      pixel.b.toDouble(),
    );
    pixel
      ..r = color.red
      ..g = color.green
      ..b = color.blue;
  }
}

void _applyLightLeak(img.Image image, EditRecipe recipe) {
  if (recipe.lightLeakId == null || recipe.lightLeakOpacity <= 0) return;
  _radialOverlay(
    image,
    x: recipe.lightLeakOffsetX,
    y: recipe.lightLeakOffsetY,
    radius: 0.7 * recipe.lightLeakScale,
    opacity: recipe.lightLeakOpacity,
    red: recipe.lightLeakId == 'magenta_edge' ? 220 : 255,
    green: recipe.lightLeakId == 'white_flash' ? 245 : 90,
    blue: recipe.lightLeakId == 'magenta_edge' ? 170 : 20,
  );
}

void _applySunRay(img.Image image, EditRecipe recipe, String projectId) {
  if (recipe.sunRayId == null || recipe.sunRayOpacity <= 0) return;
  final int baseSeed = stableEffectSeed(projectId);
  final Offset variation = effectVariationOffset(
    baseSeed: baseSeed,
    effectId: recipe.sunRayId!,
    variation: recipe.sunRayVariation,
  );
  _radialOverlay(
    image,
    x: (recipe.sunRayOffsetX + variation.dx).clamp(0, 1),
    y: (recipe.sunRayOffsetY + variation.dy).clamp(0, 1),
    radius: 0.9 * recipe.sunRayScale,
    opacity: recipe.sunRayOpacity * 0.65,
    red: 255,
    green: 225,
    blue: 150,
  );
}

void _radialOverlay(
  img.Image image, {
  required double x,
  required double y,
  required double radius,
  required double opacity,
  required int red,
  required int green,
  required int blue,
}) {
  final double scale = math.min(image.width, image.height).toDouble();
  final double centerX = x * image.width;
  final double centerY = y * image.height;
  final double pixelRadius = math.max(1.0, radius * scale);
  for (final img.Pixel pixel in image) {
    final double distance = math.sqrt(
      math.pow(pixel.x - centerX, 2) + math.pow(pixel.y - centerY, 2),
    );
    final double amount = (1 - distance / pixelRadius).clamp(0, 1) * opacity;
    if (amount <= 0) continue;
    pixel
      ..r = pixel.r * (1 - amount) + red * amount
      ..g = pixel.g * (1 - amount) + green * amount
      ..b = pixel.b * (1 - amount) + blue * amount;
  }
}

void _applyVignette(img.Image image, double intensity) {
  if (intensity <= 0) return;
  final double cx = image.width / 2;
  final double cy = image.height / 2;
  final double maximum = math.sqrt(cx * cx + cy * cy);
  for (final img.Pixel pixel in image) {
    final double distance = math.sqrt(
      math.pow(pixel.x - cx, 2) + math.pow(pixel.y - cy, 2),
    );
    final double amount =
        (math.max(0, distance / maximum - 0.35) / 0.65) * intensity * 0.85;
    pixel
      ..r = pixel.r * (1 - amount)
      ..g = pixel.g * (1 - amount)
      ..b = pixel.b * (1 - amount);
  }
}

void _applyGrain(img.Image image, double intensity, String seedSource) {
  if (intensity <= 0) return;
  final math.Random random = math.Random(
    stableEffectSeed('${stableEffectSeed(seedSource)}:grain:0'),
  );
  final double strength = intensity * 34;
  for (final img.Pixel pixel in image) {
    final double noise = (random.nextDouble() - 0.5) * strength;
    pixel
      ..r = (pixel.r + noise).clamp(0, 255)
      ..g = (pixel.g + noise).clamp(0, 255)
      ..b = (pixel.b + noise).clamp(0, 255);
  }
}

void _applyDustAndScratch(
  img.Image image,
  EditRecipe recipe,
  String seedSource,
) {
  final int baseSeed = stableEffectSeed(seedSource);
  final math.Random dustRandom = math.Random(
    stableEffectSeed('$baseSeed:${recipe.dustId}:${recipe.dustVariation}'),
  );
  if (recipe.dustId != null && recipe.dustOpacity > 0) {
    final int count = (image.width * image.height / 18000 * recipe.dustOpacity)
        .round()
        .clamp(8, 1600);
    for (int i = 0; i < count; i++) {
      final int x = dustRandom.nextInt(image.width);
      final int y = dustRandom.nextInt(image.height);
      final int radius =
          1 + dustRandom.nextInt(math.max(2, image.width ~/ 700 + 1));
      img.fillCircle(
        image,
        x: x,
        y: y,
        radius: radius,
        color: img.ColorRgba8(
          235,
          225,
          205,
          (180 * recipe.dustOpacity).round(),
        ),
      );
    }
  }
  if (recipe.scratchId != null && recipe.scratchOpacity > 0) {
    final math.Random scratchRandom = math.Random(
      stableEffectSeed(
        '$baseSeed:${recipe.scratchId}:${recipe.scratchVariation}',
      ),
    );
    final int count = (3 + recipe.scratchOpacity * 18).round();
    for (int i = 0; i < count; i++) {
      final int x = scratchRandom.nextInt(image.width);
      img.drawLine(
        image,
        x1: x,
        y1: scratchRandom.nextInt(math.max(1, image.height ~/ 3)),
        x2: (x + scratchRandom.nextInt(7) - 3).clamp(0, image.width - 1),
        y2:
            image.height -
            scratchRandom.nextInt(math.max(1, image.height ~/ 3)),
        color: img.ColorRgba8(
          245,
          235,
          215,
          (150 * recipe.scratchOpacity).round(),
        ),
        thickness: math.max(1, image.width ~/ 1400),
      );
    }
  }
}

void _applyFrame(img.Image image, EditRecipe recipe) {
  if (recipe.frameId == null || recipe.frameOpacity <= 0) return;
  final int thickness = math.max(
    2,
    (math.min(image.width, image.height) * 0.035).round(),
  );
  final bool dark =
      recipe.frameId == 'black_film' || recipe.frameId == 'classic_black';
  final img.Color color = dark
      ? img.ColorRgba8(8, 8, 8, (255 * recipe.frameOpacity).round())
      : img.ColorRgba8(247, 245, 239, (255 * recipe.frameOpacity).round());
  img.fillRect(
    image,
    x1: 0,
    y1: 0,
    x2: image.width - 1,
    y2: thickness,
    color: color,
  );
  img.fillRect(
    image,
    x1: 0,
    y1:
        image.height -
        thickness -
        (recipe.frameId!.contains('polaroid') ? thickness * 3 : 0),
    x2: image.width - 1,
    y2: image.height - 1,
    color: color,
  );
  img.fillRect(
    image,
    x1: 0,
    y1: 0,
    x2: thickness,
    y2: image.height - 1,
    color: color,
  );
  img.fillRect(
    image,
    x1: image.width - thickness,
    y1: 0,
    x2: image.width - 1,
    y2: image.height - 1,
    color: color,
  );
}

void _applyDate(img.Image image, EditRecipe recipe) {
  final String text = recipe.dateText.trim();
  if (!recipe.dateEnabled || text.isEmpty) return;
  final img.BitmapFont font = math.min(image.width, image.height) < 600
      ? img.arial24
      : img.arial48;
  int textWidth = 0;
  int textHeight = 0;
  for (final int codeUnit in text.codeUnits) {
    final img.BitmapFontCharacter? character = font.characters[codeUnit];
    if (character == null) continue;
    textWidth += character.xAdvance;
    textHeight = math.max(textHeight, character.height + character.yOffset);
  }
  final Offset position = normalizedCenteredPosition(
    normalizedX: recipe.datePositionX,
    normalizedY: recipe.datePositionY,
    outputSize: Size(image.width.toDouble(), image.height.toDouble()),
    layerSize: Size(textWidth.toDouble(), textHeight.toDouble()),
  );
  img.drawString(
    image,
    text,
    font: font,
    x: position.dx.round(),
    y: position.dy.round(),
    color: img.ColorRgb8(255, 140, 33),
  );
}
