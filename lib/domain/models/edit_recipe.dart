import 'dart:convert';

const Object _unsetEditRecipeValue = Object();

class EditRecipe {
  const EditRecipe({
    required this.version,
    required this.presetId,
    required this.brightness,
    required this.contrast,
    required this.saturation,
    required this.warmth,
    required this.fade,
    required this.grainAmount,
    required this.vignetteAmount,
    required this.dustId,
    required this.dustOpacity,
    required this.dustRotation,
    required this.dustScale,
    required this.dustOffsetX,
    required this.dustOffsetY,
    required this.dustVariation,
    required this.scratchId,
    required this.scratchOpacity,
    required this.scratchRotation,
    required this.scratchScale,
    required this.scratchOffsetX,
    required this.scratchOffsetY,
    required this.scratchVariation,
    required this.lightLeakId,
    required this.lightLeakOpacity,
    required this.lightLeakRotation,
    required this.lightLeakScale,
    required this.lightLeakOffsetX,
    required this.lightLeakOffsetY,
    required this.sunRayId,
    required this.sunRayOpacity,
    required this.sunRayRotation,
    required this.sunRayScale,
    required this.sunRayOffsetX,
    required this.sunRayOffsetY,
    required this.sunRayVariation,
    required this.dateEnabled,
    required this.dateText,
    required this.dateStyleId,
    required this.datePositionX,
    required this.datePositionY,
    required this.dateIncludeTime,
    required this.frameId,
    required this.frameOpacity,
    required this.cropRatio,
    required this.cropScale,
    required this.cropOffsetX,
    required this.cropOffsetY,
    required this.cropGeometryVersion,
    required this.cropLeft,
    required this.cropTop,
    required this.cropRight,
    required this.cropBottom,
    required this.rotationQuarterTurns,
  });

  final int version;

  final String? presetId;

  final double brightness;
  final double contrast;
  final double saturation;
  final double warmth;
  final double fade;

  final double grainAmount;
  final double vignetteAmount;

  final String? dustId;
  final double dustOpacity;
  final double dustRotation;
  final double dustScale;
  final double dustOffsetX;
  final double dustOffsetY;
  final int dustVariation;

  final String? scratchId;
  final double scratchOpacity;
  final double scratchRotation;
  final double scratchScale;
  final double scratchOffsetX;
  final double scratchOffsetY;
  final int scratchVariation;

  final String? lightLeakId;
  final double lightLeakOpacity;
  final double lightLeakRotation;
  final double lightLeakScale;
  final double lightLeakOffsetX;
  final double lightLeakOffsetY;

  final String? sunRayId;
  final double sunRayOpacity;
  final double sunRayRotation;
  final double sunRayScale;
  final double sunRayOffsetX;
  final double sunRayOffsetY;
  final int sunRayVariation;

  final bool dateEnabled;
  final String dateText;
  final String dateStyleId;
  final double datePositionX;
  final double datePositionY;
  final bool dateIncludeTime;

  final String? frameId;
  final double frameOpacity;

  /// original, square, 4_3, 3_4 veya 16_9.
  final String cropRatio;

  /// Kırpma alanındaki fotoğraf yakınlaştırması.
  final double cropScale;

  /// -1.0 ile 1.0 arasında normalize edilmiş yatay konum.
  final double cropOffsetX;

  /// Eski sürümlerde kullanılan dikey konum alanı.
  final double cropOffsetY;

  /// 1 olduğunda normalize edilmiş gerçek kırpma dikdörtgeni kullanılır.
  final int cropGeometryVersion;

  /// Döndürülmüş görüntü üzerinde 0.0 ile 1.0 arasında kırpma sınırları.
  final double cropLeft;
  final double cropTop;
  final double cropRight;
  final double cropBottom;

  /// Saat yönünde 90 derecelik dönüş sayısı.
  final int rotationQuarterTurns;

  factory EditRecipe.initial() {
    return const EditRecipe(
      version: 3,
      presetId: null,
      brightness: 0,
      contrast: 0,
      saturation: 0,
      warmth: 0,
      fade: 0,
      grainAmount: 0,
      vignetteAmount: 0,
      dustId: null,
      dustOpacity: 0,
      dustRotation: 0,
      dustScale: 1,
      dustOffsetX: 0.5,
      dustOffsetY: 0.5,
      dustVariation: 0,
      scratchId: null,
      scratchOpacity: 0,
      scratchRotation: 0,
      scratchScale: 1,
      scratchOffsetX: 0.5,
      scratchOffsetY: 0.5,
      scratchVariation: 0,
      lightLeakId: null,
      lightLeakOpacity: 0,
      lightLeakRotation: 0,
      lightLeakScale: 1,
      lightLeakOffsetX: 0.5,
      lightLeakOffsetY: 0.5,
      sunRayId: null,
      sunRayOpacity: 0,
      sunRayRotation: 0,
      sunRayScale: 1,
      sunRayOffsetX: 0.5,
      sunRayOffsetY: 0.5,
      sunRayVariation: 0,
      dateEnabled: false,
      dateText: '',
      dateStyleId: 'orange_camera',
      datePositionX: 0.78,
      datePositionY: 0.88,
      dateIncludeTime: false,
      frameId: null,
      frameOpacity: 0,
      cropRatio: 'original',
      cropScale: 1,
      cropOffsetX: 0,
      cropOffsetY: 0,
      cropGeometryVersion: 1,
      cropLeft: 0,
      cropTop: 0,
      cropRight: 1,
      cropBottom: 1,
      rotationQuarterTurns: 0,
    );
  }

  factory EditRecipe.fromJson(Map<String, dynamic> json) {
    final EditRecipe defaults = EditRecipe.initial();

    final int parsedQuarterTurns = _readQuarterTurns(json);

    final _CropEdges cropEdges = _normalizeCropEdges(
      left: _readDouble(json['cropLeft'], defaults.cropLeft),
      top: _readDouble(json['cropTop'], defaults.cropTop),
      right: _readDouble(json['cropRight'], defaults.cropRight),
      bottom: _readDouble(json['cropBottom'], defaults.cropBottom),
    );

    return EditRecipe(
      version: _readInt(json['version'], defaults.version),
      presetId: _readNullableString(json['presetId']),
      brightness: _readDouble(
        json['brightness'],
        defaults.brightness,
      ).clamp(-1.0, 1.0).toDouble(),
      contrast: _readDouble(
        json['contrast'],
        defaults.contrast,
      ).clamp(-1.0, 1.0).toDouble(),
      saturation: _readDouble(
        json['saturation'],
        defaults.saturation,
      ).clamp(-1.0, 1.0).toDouble(),
      warmth: _readDouble(
        json['warmth'],
        defaults.warmth,
      ).clamp(-1.0, 1.0).toDouble(),
      fade: _readDouble(json['fade'], defaults.fade).clamp(0.0, 1.0).toDouble(),
      grainAmount: _readDouble(
        json['grainAmount'],
        defaults.grainAmount,
      ).clamp(0.0, 1.0).toDouble(),
      vignetteAmount: _readDouble(
        json['vignetteAmount'],
        defaults.vignetteAmount,
      ).clamp(0.0, 1.0).toDouble(),
      dustId: _readNullableString(json['dustId']),
      dustOpacity: _readDouble(
        json['dustOpacity'],
        defaults.dustOpacity,
      ).clamp(0.0, 1.0).toDouble(),
      dustRotation: _readDouble(json['dustRotation'], defaults.dustRotation),
      dustScale: _readDouble(
        json['dustScale'],
        defaults.dustScale,
      ).clamp(0.25, 4.0).toDouble(),
      dustOffsetX: _readDouble(
        json['dustOffsetX'],
        defaults.dustOffsetX,
      ).clamp(0.0, 1.0).toDouble(),
      dustOffsetY: _readDouble(
        json['dustOffsetY'],
        defaults.dustOffsetY,
      ).clamp(0.0, 1.0).toDouble(),
      dustVariation: _readInt(
        json['dustVariation'],
        0,
      ).clamp(0, 999999).toInt(),
      scratchId: _readNullableString(json['scratchId']),
      scratchOpacity: _readDouble(
        json['scratchOpacity'],
        defaults.scratchOpacity,
      ).clamp(0.0, 1.0).toDouble(),
      scratchRotation: _readDouble(
        json['scratchRotation'],
        defaults.scratchRotation,
      ),
      scratchScale: _readDouble(
        json['scratchScale'],
        defaults.scratchScale,
      ).clamp(0.25, 4.0).toDouble(),
      scratchOffsetX: _readDouble(
        json['scratchOffsetX'],
        defaults.scratchOffsetX,
      ).clamp(0.0, 1.0).toDouble(),
      scratchOffsetY: _readDouble(
        json['scratchOffsetY'],
        defaults.scratchOffsetY,
      ).clamp(0.0, 1.0).toDouble(),
      scratchVariation: _readInt(
        json['scratchVariation'],
        0,
      ).clamp(0, 999999).toInt(),
      lightLeakId: _readNullableString(json['lightLeakId']),
      lightLeakOpacity: _readDouble(
        json['lightLeakOpacity'],
        defaults.lightLeakOpacity,
      ).clamp(0.0, 1.0).toDouble(),
      lightLeakRotation: _readDouble(
        json['lightLeakRotation'],
        defaults.lightLeakRotation,
      ),
      lightLeakScale: _readDouble(
        json['lightLeakScale'],
        defaults.lightLeakScale,
      ).clamp(0.25, 4.0).toDouble(),
      lightLeakOffsetX: _readDouble(
        json['lightLeakOffsetX'],
        defaults.lightLeakOffsetX,
      ).clamp(0.0, 1.0).toDouble(),
      lightLeakOffsetY: _readDouble(
        json['lightLeakOffsetY'],
        defaults.lightLeakOffsetY,
      ).clamp(0.0, 1.0).toDouble(),
      sunRayId: _readNullableString(json['sunRayId']),
      sunRayOpacity: _readDouble(
        json['sunRayOpacity'],
        defaults.sunRayOpacity,
      ).clamp(0.0, 1.0).toDouble(),
      sunRayRotation: _readDouble(
        json['sunRayRotation'],
        defaults.sunRayRotation,
      ),
      sunRayScale: _readDouble(
        json['sunRayScale'],
        defaults.sunRayScale,
      ).clamp(0.25, 4.0).toDouble(),
      sunRayOffsetX: _readDouble(
        json['sunRayOffsetX'],
        defaults.sunRayOffsetX,
      ).clamp(0.0, 1.0).toDouble(),
      sunRayOffsetY: _readDouble(
        json['sunRayOffsetY'],
        defaults.sunRayOffsetY,
      ).clamp(0.0, 1.0).toDouble(),
      sunRayVariation: _readInt(
        json['sunRayVariation'],
        0,
      ).clamp(0, 999999).toInt(),
      dateEnabled: _readBool(json['dateEnabled'], defaults.dateEnabled),
      dateText: _readString(json['dateText'], defaults.dateText),
      dateStyleId: _readString(json['dateStyleId'], defaults.dateStyleId),
      datePositionX: _readDouble(
        json['datePositionX'],
        defaults.datePositionX,
      ).clamp(0.0, 1.0).toDouble(),
      datePositionY: _readDouble(
        json['datePositionY'],
        defaults.datePositionY,
      ).clamp(0.0, 1.0).toDouble(),
      dateIncludeTime: _readBool(json['dateIncludeTime'], false),
      frameId: _readNullableString(json['frameId']),
      frameOpacity: _readDouble(
        json['frameOpacity'],
        defaults.frameOpacity,
      ).clamp(0.0, 1.0).toDouble(),
      cropRatio: _normalizeCropRatio(
        _readString(json['cropRatio'], defaults.cropRatio),
      ),
      cropScale: _readDouble(
        json['cropScale'],
        defaults.cropScale,
      ).clamp(1.0, 3.0).toDouble(),
      cropOffsetX: _readDouble(
        json['cropOffsetX'],
        defaults.cropOffsetX,
      ).clamp(-1.0, 1.0).toDouble(),
      cropOffsetY: _readDouble(
        json['cropOffsetY'],
        defaults.cropOffsetY,
      ).clamp(-1.0, 1.0).toDouble(),
      cropGeometryVersion: _readInt(
        json['cropGeometryVersion'],
        json.containsKey('cropLeft') ? 1 : 0,
      ).clamp(0, 1).toInt(),
      cropLeft: cropEdges.left,
      cropTop: cropEdges.top,
      cropRight: cropEdges.right,
      cropBottom: cropEdges.bottom,
      rotationQuarterTurns: _normalizeQuarterTurns(parsedQuarterTurns),
    );
  }

  factory EditRecipe.fromJsonString(String source) {
    if (source.trim().isEmpty) {
      return EditRecipe.initial();
    }

    try {
      final Object? decoded = jsonDecode(source);

      if (decoded is Map<String, dynamic>) {
        return EditRecipe.fromJson(decoded);
      }

      if (decoded is Map) {
        return EditRecipe.fromJson(
          decoded.map((key, value) => MapEntry(key.toString(), value)),
        );
      }
    } catch (_) {
      // Bozuk veya eski tarif uygulamayı düşürmemelidir.
    }

    return EditRecipe.initial();
  }

  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'version': version,
      'presetId': presetId,
      'brightness': brightness,
      'contrast': contrast,
      'saturation': saturation,
      'warmth': warmth,
      'fade': fade,
      'grainAmount': grainAmount,
      'vignetteAmount': vignetteAmount,
      'dustId': dustId,
      'dustOpacity': dustOpacity,
      'dustRotation': dustRotation,
      'dustScale': dustScale,
      'dustOffsetX': dustOffsetX,
      'dustOffsetY': dustOffsetY,
      'dustVariation': dustVariation,
      'scratchId': scratchId,
      'scratchOpacity': scratchOpacity,
      'scratchRotation': scratchRotation,
      'scratchScale': scratchScale,
      'scratchOffsetX': scratchOffsetX,
      'scratchOffsetY': scratchOffsetY,
      'scratchVariation': scratchVariation,
      'lightLeakId': lightLeakId,
      'lightLeakOpacity': lightLeakOpacity,
      'lightLeakRotation': lightLeakRotation,
      'lightLeakScale': lightLeakScale,
      'lightLeakOffsetX': lightLeakOffsetX,
      'lightLeakOffsetY': lightLeakOffsetY,
      'sunRayId': sunRayId,
      'sunRayOpacity': sunRayOpacity,
      'sunRayRotation': sunRayRotation,
      'sunRayScale': sunRayScale,
      'sunRayOffsetX': sunRayOffsetX,
      'sunRayOffsetY': sunRayOffsetY,
      'sunRayVariation': sunRayVariation,
      'dateEnabled': dateEnabled,
      'dateText': dateText,
      'dateStyleId': dateStyleId,
      'datePositionX': datePositionX,
      'datePositionY': datePositionY,
      'dateIncludeTime': dateIncludeTime,
      'frameId': frameId,
      'frameOpacity': frameOpacity,
      'cropRatio': cropRatio,
      'cropScale': cropScale,
      'cropOffsetX': cropOffsetX,
      'cropOffsetY': cropOffsetY,
      'cropGeometryVersion': cropGeometryVersion,
      'cropLeft': cropLeft,
      'cropTop': cropTop,
      'cropRight': cropRight,
      'cropBottom': cropBottom,
      'rotationQuarterTurns': _normalizeQuarterTurns(rotationQuarterTurns),
    };
  }

  String toJsonString() {
    return jsonEncode(toJson());
  }

  EditRecipe copyWith({
    int? version,
    Object? presetId = _unsetEditRecipeValue,
    double? brightness,
    double? contrast,
    double? saturation,
    double? warmth,
    double? fade,
    double? grainAmount,
    double? vignetteAmount,
    Object? dustId = _unsetEditRecipeValue,
    double? dustOpacity,
    double? dustRotation,
    double? dustScale,
    double? dustOffsetX,
    double? dustOffsetY,
    int? dustVariation,
    Object? scratchId = _unsetEditRecipeValue,
    double? scratchOpacity,
    double? scratchRotation,
    double? scratchScale,
    double? scratchOffsetX,
    double? scratchOffsetY,
    int? scratchVariation,
    Object? lightLeakId = _unsetEditRecipeValue,
    double? lightLeakOpacity,
    double? lightLeakRotation,
    double? lightLeakScale,
    double? lightLeakOffsetX,
    double? lightLeakOffsetY,
    Object? sunRayId = _unsetEditRecipeValue,
    double? sunRayOpacity,
    double? sunRayRotation,
    double? sunRayScale,
    double? sunRayOffsetX,
    double? sunRayOffsetY,
    int? sunRayVariation,
    bool? dateEnabled,
    String? dateText,
    String? dateStyleId,
    double? datePositionX,
    double? datePositionY,
    bool? dateIncludeTime,
    Object? frameId = _unsetEditRecipeValue,
    double? frameOpacity,
    String? cropRatio,
    double? cropScale,
    double? cropOffsetX,
    double? cropOffsetY,
    int? cropGeometryVersion,
    double? cropLeft,
    double? cropTop,
    double? cropRight,
    double? cropBottom,
    int? rotationQuarterTurns,
  }) {
    return EditRecipe(
      version: version ?? this.version,
      presetId: identical(presetId, _unsetEditRecipeValue)
          ? this.presetId
          : presetId as String?,
      brightness: brightness ?? this.brightness,
      contrast: contrast ?? this.contrast,
      saturation: saturation ?? this.saturation,
      warmth: warmth ?? this.warmth,
      fade: fade ?? this.fade,
      grainAmount: grainAmount ?? this.grainAmount,
      vignetteAmount: vignetteAmount ?? this.vignetteAmount,
      dustId: identical(dustId, _unsetEditRecipeValue)
          ? this.dustId
          : dustId as String?,
      dustOpacity: dustOpacity ?? this.dustOpacity,
      dustRotation: dustRotation ?? this.dustRotation,
      dustScale: dustScale ?? this.dustScale,
      dustOffsetX: dustOffsetX ?? this.dustOffsetX,
      dustOffsetY: dustOffsetY ?? this.dustOffsetY,
      dustVariation: dustVariation ?? this.dustVariation,
      scratchId: identical(scratchId, _unsetEditRecipeValue)
          ? this.scratchId
          : scratchId as String?,
      scratchOpacity: scratchOpacity ?? this.scratchOpacity,
      scratchRotation: scratchRotation ?? this.scratchRotation,
      scratchScale: scratchScale ?? this.scratchScale,
      scratchOffsetX: scratchOffsetX ?? this.scratchOffsetX,
      scratchOffsetY: scratchOffsetY ?? this.scratchOffsetY,
      scratchVariation: scratchVariation ?? this.scratchVariation,
      lightLeakId: identical(lightLeakId, _unsetEditRecipeValue)
          ? this.lightLeakId
          : lightLeakId as String?,
      lightLeakOpacity: lightLeakOpacity ?? this.lightLeakOpacity,
      lightLeakRotation: lightLeakRotation ?? this.lightLeakRotation,
      lightLeakScale: lightLeakScale ?? this.lightLeakScale,
      lightLeakOffsetX: lightLeakOffsetX ?? this.lightLeakOffsetX,
      lightLeakOffsetY: lightLeakOffsetY ?? this.lightLeakOffsetY,
      sunRayId: identical(sunRayId, _unsetEditRecipeValue)
          ? this.sunRayId
          : sunRayId as String?,
      sunRayOpacity: sunRayOpacity ?? this.sunRayOpacity,
      sunRayRotation: sunRayRotation ?? this.sunRayRotation,
      sunRayScale: sunRayScale ?? this.sunRayScale,
      sunRayOffsetX: sunRayOffsetX ?? this.sunRayOffsetX,
      sunRayOffsetY: sunRayOffsetY ?? this.sunRayOffsetY,
      sunRayVariation: sunRayVariation ?? this.sunRayVariation,
      dateEnabled: dateEnabled ?? this.dateEnabled,
      dateText: dateText ?? this.dateText,
      dateStyleId: dateStyleId ?? this.dateStyleId,
      datePositionX: datePositionX ?? this.datePositionX,
      datePositionY: datePositionY ?? this.datePositionY,
      dateIncludeTime: dateIncludeTime ?? this.dateIncludeTime,
      frameId: identical(frameId, _unsetEditRecipeValue)
          ? this.frameId
          : frameId as String?,
      frameOpacity: frameOpacity ?? this.frameOpacity,
      cropRatio: _normalizeCropRatio(cropRatio ?? this.cropRatio),
      cropScale: (cropScale ?? this.cropScale).clamp(1.0, 3.0).toDouble(),
      cropOffsetX: (cropOffsetX ?? this.cropOffsetX)
          .clamp(-1.0, 1.0)
          .toDouble(),
      cropOffsetY: (cropOffsetY ?? this.cropOffsetY)
          .clamp(-1.0, 1.0)
          .toDouble(),
      cropGeometryVersion: (cropGeometryVersion ?? this.cropGeometryVersion)
          .clamp(0, 1)
          .toInt(),
      cropLeft: _normalizeCropEdges(
        left: cropLeft ?? this.cropLeft,
        top: cropTop ?? this.cropTop,
        right: cropRight ?? this.cropRight,
        bottom: cropBottom ?? this.cropBottom,
      ).left,
      cropTop: _normalizeCropEdges(
        left: cropLeft ?? this.cropLeft,
        top: cropTop ?? this.cropTop,
        right: cropRight ?? this.cropRight,
        bottom: cropBottom ?? this.cropBottom,
      ).top,
      cropRight: _normalizeCropEdges(
        left: cropLeft ?? this.cropLeft,
        top: cropTop ?? this.cropTop,
        right: cropRight ?? this.cropRight,
        bottom: cropBottom ?? this.cropBottom,
      ).right,
      cropBottom: _normalizeCropEdges(
        left: cropLeft ?? this.cropLeft,
        top: cropTop ?? this.cropTop,
        right: cropRight ?? this.cropRight,
        bottom: cropBottom ?? this.cropBottom,
      ).bottom,
      rotationQuarterTurns: _normalizeQuarterTurns(
        rotationQuarterTurns ?? this.rotationQuarterTurns,
      ),
    );
  }
}

class _CropEdges {
  const _CropEdges({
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

_CropEdges _normalizeCropEdges({
  required double left,
  required double top,
  required double right,
  required double bottom,
}) {
  const double minimumSize = 0.02;

  double safeLeft = left.clamp(0.0, 1.0).toDouble();
  double safeTop = top.clamp(0.0, 1.0).toDouble();
  double safeRight = right.clamp(0.0, 1.0).toDouble();
  double safeBottom = bottom.clamp(0.0, 1.0).toDouble();

  if (safeRight < safeLeft) {
    final double temporary = safeLeft;
    safeLeft = safeRight;
    safeRight = temporary;
  }

  if (safeBottom < safeTop) {
    final double temporary = safeTop;
    safeTop = safeBottom;
    safeBottom = temporary;
  }

  if (safeRight - safeLeft < minimumSize) {
    safeRight = (safeLeft + minimumSize).clamp(0.0, 1.0).toDouble();
    safeLeft = (safeRight - minimumSize).clamp(0.0, 1.0).toDouble();
  }

  if (safeBottom - safeTop < minimumSize) {
    safeBottom = (safeTop + minimumSize).clamp(0.0, 1.0).toDouble();
    safeTop = (safeBottom - minimumSize).clamp(0.0, 1.0).toDouble();
  }

  return _CropEdges(
    left: safeLeft,
    top: safeTop,
    right: safeRight,
    bottom: safeBottom,
  );
}

double _readDouble(Object? value, double fallback) {
  if (value is num) {
    return value.toDouble();
  }

  return double.tryParse(value?.toString() ?? '') ?? fallback;
}

int _readInt(Object? value, int fallback) {
  if (value is num) {
    return value.toInt();
  }

  return int.tryParse(value?.toString() ?? '') ?? fallback;
}

bool _readBool(Object? value, bool fallback) {
  if (value is bool) {
    return value;
  }

  if (value == 1 || value == '1') {
    return true;
  }

  if (value == 0 || value == '0') {
    return false;
  }

  if (value is String) {
    final String normalized = value.toLowerCase().trim();

    if (normalized == 'true') {
      return true;
    }

    if (normalized == 'false') {
      return false;
    }
  }

  return fallback;
}

String _readString(Object? value, String fallback) {
  if (value == null) {
    return fallback;
  }

  return value.toString();
}

String? _readNullableString(Object? value) {
  if (value == null) {
    return null;
  }

  final String normalized = value.toString().trim();

  if (normalized.isEmpty || normalized.toLowerCase() == 'null') {
    return null;
  }

  return normalized;
}

int _readQuarterTurns(Map<String, dynamic> json) {
  if (json.containsKey('rotationQuarterTurns')) {
    return _readInt(json['rotationQuarterTurns'], 0);
  }

  final int legacyRotation = _readInt(json['rotation'], 0);

  if (legacyRotation.abs() <= 3) {
    return legacyRotation;
  }

  return (legacyRotation / 90).round();
}

int _normalizeQuarterTurns(int value) {
  return ((value % 4) + 4) % 4;
}

String _normalizeCropRatio(String value) {
  const Set<String> supported = {
    'free',
    'original',
    'square',
    '4_3',
    '3_4',
    '16_9',
  };

  return supported.contains(value) ? value : 'original';
}
