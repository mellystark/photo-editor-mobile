import 'dart:math' as math;

enum ExportFormat {
  jpeg('JPEG', 'jpg', 'image/jpeg'),
  png('PNG', 'png', 'image/png');

  const ExportFormat(this.label, this.extension, this.mimeType);

  final String label;
  final String extension;
  final String mimeType;
}

enum ExportQuality {
  standard(label: 'Standart', maxLongEdge: 2048, jpegQuality: 88),
  high(label: 'Yüksek', maxLongEdge: 4096, jpegQuality: 92),
  original(label: 'Orijinal çözünürlük', maxLongEdge: null, jpegQuality: 95);

  const ExportQuality({
    required this.label,
    required this.maxLongEdge,
    required this.jpegQuality,
  });

  final String label;
  final int? maxLongEdge;
  final int jpegQuality;
}

enum ExportStage {
  idle,
  preparing,
  rendering,
  encoding,
  saving,
  completed,
  failed,
}

class ExportOptions {
  const ExportOptions({
    this.quality = ExportQuality.high,
    this.format = ExportFormat.jpeg,
    this.preserveCaptureDate = true,
    this.removeLocationMetadata = true,
  });

  final ExportQuality quality;
  final ExportFormat format;
  final bool preserveCaptureDate;
  final bool removeLocationMetadata;
}

class ExportResult {
  const ExportResult({
    required this.filePath,
    required this.displayName,
    required this.format,
    required this.width,
    required this.height,
    this.galleryUri,
  });

  final String filePath;
  final String displayName;
  final ExportFormat format;
  final int width;
  final int height;
  final String? galleryUri;
}

class ExportState {
  const ExportState({
    this.stage = ExportStage.idle,
    this.progress = 0,
    this.result,
    this.errorMessage,
  });

  final ExportStage stage;
  final double progress;
  final ExportResult? result;
  final String? errorMessage;
}

class ExportMemoryPlan {
  const ExportMemoryPlan({
    required this.sourceWidth,
    required this.sourceHeight,
    required this.outputWidth,
    required this.outputHeight,
    required this.tileSize,
    required this.estimatedWorkingBytes,
    required this.estimatedRawSurfaceBytes,
  });

  final int sourceWidth;
  final int sourceHeight;
  final int outputWidth;
  final int outputHeight;
  final int tileSize;
  final int estimatedWorkingBytes;
  final int estimatedRawSurfaceBytes;

  int get tileCount =>
      (outputWidth / tileSize).ceil() * (outputHeight / tileSize).ceil();

  Iterable<ExportTile> get tiles sync* {
    for (int top = 0; top < outputHeight; top += tileSize) {
      for (int left = 0; left < outputWidth; left += tileSize) {
        yield ExportTile(
          left: left,
          top: top,
          width: (outputWidth - left).clamp(1, tileSize),
          height: (outputHeight - top).clamp(1, tileSize),
          outputWidth: outputWidth,
          outputHeight: outputHeight,
        );
      }
    }
  }

  factory ExportMemoryPlan.calculate({
    required int sourceWidth,
    required int sourceHeight,
    required double cropWidth,
    required double cropHeight,
    required ExportQuality quality,
    int quarterTurns = 0,
    int memoryBudgetBytes = 192 * 1024 * 1024,
  }) {
    if (sourceWidth <= 0 || sourceHeight <= 0) {
      throw ArgumentError('Kaynak boyutları sıfırdan büyük olmalıdır.');
    }
    final int turns = ((quarterTurns % 4) + 4) % 4;
    final int orientedWidth = turns.isOdd ? sourceHeight : sourceWidth;
    final int orientedHeight = turns.isOdd ? sourceWidth : sourceHeight;
    int width = (orientedWidth * cropWidth.clamp(0.02, 1)).round();
    int height = (orientedHeight * cropHeight.clamp(0.02, 1)).round();
    final int? edge = quality.maxLongEdge;
    if (edge != null) {
      final double scale = edge / (width > height ? width : height);
      if (scale < 1) {
        width = (width * scale).round();
        height = (height * scale).round();
      }
    }
    // Decoder, effect buffer ve encoder geçişi için aynı anda en fazla üç
    // RGBA tile bütçelenir. Boyutlar 256'nın katına indirilerek region decoder
    // ve mmap sayfa erişimi öngörülebilir tutulur.
    final int budgetedEdge = math.sqrt(memoryBudgetBytes / (3 * 4)).floor();
    final int budgetAlignedEdge = budgetedEdge ~/ 256 * 256;
    final int policyMaximum = memoryBudgetBytes < 128 * 1024 * 1024
        ? 512
        : memoryBudgetBytes < 256 * 1024 * 1024
        ? 1024
        : 2048;
    final int tileSize = budgetAlignedEdge.clamp(256, policyMaximum);
    return ExportMemoryPlan(
      sourceWidth: sourceWidth,
      sourceHeight: sourceHeight,
      outputWidth: width.clamp(1, orientedWidth),
      outputHeight: height.clamp(1, orientedHeight),
      tileSize: tileSize,
      estimatedWorkingBytes: tileSize * tileSize * 12,
      estimatedRawSurfaceBytes: width * height * 4,
    );
  }
}

class ExportTile {
  const ExportTile({
    required this.left,
    required this.top,
    required this.width,
    required this.height,
    required this.outputWidth,
    required this.outputHeight,
  });

  final int left;
  final int top;
  final int width;
  final int height;
  final int outputWidth;
  final int outputHeight;

  int get right => left + width;
  int get bottom => top + height;

  double get normalizedLeft => left / outputWidth;
  double get normalizedTop => top / outputHeight;
  double get normalizedRight => right / outputWidth;
  double get normalizedBottom => bottom / outputHeight;
}

class NormalizedExportRect {
  const NormalizedExportRect({
    required this.left,
    required this.top,
    required this.right,
    required this.bottom,
  });

  final double left;
  final double top;
  final double right;
  final double bottom;
}

NormalizedExportRect mapOrientedRectToSource({
  required double left,
  required double top,
  required double right,
  required double bottom,
  required int quarterTurns,
}) {
  final int turns = ((quarterTurns % 4) + 4) % 4;
  final List<(double, double)> corners = <(double, double)>[
    (left, top),
    (right, top),
    (left, bottom),
    (right, bottom),
  ];
  final List<(double, double)> source = corners
      .map(((double, double) point) {
        final (double x, double y) = point;
        return switch (turns) {
          0 => (x, y),
          1 => (y, 1 - x),
          2 => (1 - x, 1 - y),
          _ => (1 - y, x),
        };
      })
      .toList(growable: false);
  final Iterable<double> xs = source.map((point) => point.$1);
  final Iterable<double> ys = source.map((point) => point.$2);
  return NormalizedExportRect(
    left: xs.reduce((a, b) => a < b ? a : b).clamp(0, 1),
    top: ys.reduce((a, b) => a < b ? a : b).clamp(0, 1),
    right: xs.reduce((a, b) => a > b ? a : b).clamp(0, 1),
    bottom: ys.reduce((a, b) => a > b ? a : b).clamp(0, 1),
  );
}

class ExportCancellationToken {
  bool _cancelled = false;
  VoidCallback? _onCancel;
  bool get isCancelled => _cancelled;
  void cancel() {
    if (_cancelled) return;
    _cancelled = true;
    _onCancel?.call();
  }

  void attach(VoidCallback callback) {
    _onCancel = callback;
    if (_cancelled) callback();
  }

  void detach() {
    _onCancel = null;
  }
}

typedef VoidCallback = void Function();

String createExportFileName(DateTime date, ExportFormat format) {
  String two(int value) => value.toString().padLeft(2, '0');

  return 'AnalogLab_${date.year}${two(date.month)}${two(date.day)}_'
      '${two(date.hour)}${two(date.minute)}${two(date.second)}.'
      '${format.extension}';
}
