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
  });

  final int sourceWidth;
  final int sourceHeight;
  final int outputWidth;
  final int outputHeight;
  final int tileSize;
  final int estimatedWorkingBytes;

  int get tileCount =>
      (outputWidth / tileSize).ceil() * (outputHeight / tileSize).ceil();

  factory ExportMemoryPlan.calculate({
    required int sourceWidth,
    required int sourceHeight,
    required double cropWidth,
    required double cropHeight,
    required ExportQuality quality,
    int memoryBudgetBytes = 192 * 1024 * 1024,
  }) {
    int width = (sourceWidth * cropWidth.clamp(0.02, 1)).round();
    int height = (sourceHeight * cropHeight.clamp(0.02, 1)).round();
    final int? edge = quality.maxLongEdge;
    if (edge != null) {
      final double scale = edge / (width > height ? width : height);
      if (scale < 1) {
        width = (width * scale).round();
        height = (height * scale).round();
      }
    }
    final int tileSize = memoryBudgetBytes < 128 * 1024 * 1024 ? 512 : 1024;
    return ExportMemoryPlan(
      sourceWidth: sourceWidth,
      sourceHeight: sourceHeight,
      outputWidth: width.clamp(1, sourceWidth),
      outputHeight: height.clamp(1, sourceHeight),
      tileSize: tileSize,
      estimatedWorkingBytes: tileSize * tileSize * 12,
    );
  }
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
