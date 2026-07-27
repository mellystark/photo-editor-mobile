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
  });

  final ExportQuality quality;
  final ExportFormat format;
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

const List<String> exportLayerOrder = <String>[
  'geometry',
  'color',
  'lightLeak',
  'sunRay',
  'vignette',
  'grain',
  'dustScratch',
  'frame',
  'dateTime',
];

String createExportFileName(DateTime date, ExportFormat format) {
  String two(int value) => value.toString().padLeft(2, '0');

  return 'AnalogLab_${date.year}${two(date.month)}${two(date.day)}_'
      '${two(date.hour)}${two(date.minute)}${two(date.second)}.'
      '${format.extension}';
}
