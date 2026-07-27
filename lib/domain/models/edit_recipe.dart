import 'dart:convert';

const Object _unsetRecipeValue = Object();

/// Fotoğrafa uygulanacak bütün düzenleme ayarlarını taşır.
///
/// Fotoğrafın kendisini değiştirmek yerine bu ayarları saklarız.
/// Önizleme ve yüksek çözünürlüklü dışa aktarma aynı tarifi kullanır.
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
    required this.scratchId,
    required this.scratchOpacity,
    required this.lightLeakId,
    required this.lightLeakOpacity,
    required this.lightLeakRotation,
    required this.lightLeakScale,
    required this.lightLeakOffsetX,
    required this.lightLeakOffsetY,
    required this.sunRayId,
    required this.sunRayOpacity,
    required this.dateEnabled,
    required this.dateText,
    required this.dateStyleId,
    required this.datePositionX,
    required this.datePositionY,
    required this.frameId,
    required this.frameOpacity,
    required this.cropRatio,
    required this.rotation,
  });

  static const int currentVersion = 1;

  /// JSON yapısının sürümü.
  final int version;

  /// Seçilen hazır veya kullanıcı preseti.
  final String? presetId;

  /// Temel renk ayarları. Aralık: -1.0 ile 1.0.
  final double brightness;
  final double contrast;
  final double saturation;
  final double warmth;

  /// Aralık: 0.0 ile 1.0.
  final double fade;
  final double grainAmount;
  final double vignetteAmount;

  final String? dustId;
  final double dustOpacity;

  final String? scratchId;
  final double scratchOpacity;

  final String? lightLeakId;
  final double lightLeakOpacity;
  final double lightLeakRotation;
  final double lightLeakScale;
  final double lightLeakOffsetX;
  final double lightLeakOffsetY;

  final String? sunRayId;
  final double sunRayOpacity;

  final bool dateEnabled;
  final String dateText;
  final String dateStyleId;

  /// Fotoğraf üzerindeki oransal konumlar. Aralık: 0.0 ile 1.0.
  final double datePositionX;
  final double datePositionY;

  final String? frameId;
  final double frameOpacity;

  final String cropRatio;

  /// Saat yönünde dönüş açısı.
  final int rotation;

  factory EditRecipe.initial() {
    return const EditRecipe(
      version: currentVersion,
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
      scratchId: null,
      scratchOpacity: 0,
      lightLeakId: null,
      lightLeakOpacity: 0,
      lightLeakRotation: 0,
      lightLeakScale: 1,
      lightLeakOffsetX: 0.5,
      lightLeakOffsetY: 0.5,
      sunRayId: null,
      sunRayOpacity: 0,
      dateEnabled: false,
      dateText: '',
      dateStyleId: 'orange_camera',
      datePositionX: 0.92,
      datePositionY: 0.92,
      frameId: null,
      frameOpacity: 1,
      cropRatio: 'original',
      rotation: 0,
    );
  }

  factory EditRecipe.fromJson(Map<String, dynamic> json) {
    return EditRecipe(
      version: _readInt(
        json,
        'version',
        currentVersion,
        minimum: 1,
        maximum: currentVersion,
      ),
      presetId: _readNullableString(json, 'presetId'),
      brightness: _readDouble(json, 'brightness', 0, minimum: -1, maximum: 1),
      contrast: _readDouble(json, 'contrast', 0, minimum: -1, maximum: 1),
      saturation: _readDouble(json, 'saturation', 0, minimum: -1, maximum: 1),
      warmth: _readDouble(json, 'warmth', 0, minimum: -1, maximum: 1),
      fade: _readDouble(json, 'fade', 0, minimum: 0, maximum: 1),
      grainAmount: _readDouble(json, 'grainAmount', 0, minimum: 0, maximum: 1),
      vignetteAmount: _readDouble(
        json,
        'vignetteAmount',
        0,
        minimum: 0,
        maximum: 1,
      ),
      dustId: _readNullableString(json, 'dustId'),
      dustOpacity: _readDouble(json, 'dustOpacity', 0, minimum: 0, maximum: 1),
      scratchId: _readNullableString(json, 'scratchId'),
      scratchOpacity: _readDouble(
        json,
        'scratchOpacity',
        0,
        minimum: 0,
        maximum: 1,
      ),
      lightLeakId: _readNullableString(json, 'lightLeakId'),
      lightLeakOpacity: _readDouble(
        json,
        'lightLeakOpacity',
        0,
        minimum: 0,
        maximum: 1,
      ),
      lightLeakRotation: _readDouble(
        json,
        'lightLeakRotation',
        0,
        minimum: -360,
        maximum: 360,
      ),
      lightLeakScale: _readDouble(
        json,
        'lightLeakScale',
        1,
        minimum: 0.25,
        maximum: 4,
      ),
      lightLeakOffsetX: _readDouble(
        json,
        'lightLeakOffsetX',
        0.5,
        minimum: 0,
        maximum: 1,
      ),
      lightLeakOffsetY: _readDouble(
        json,
        'lightLeakOffsetY',
        0.5,
        minimum: 0,
        maximum: 1,
      ),
      sunRayId: _readNullableString(json, 'sunRayId'),
      sunRayOpacity: _readDouble(
        json,
        'sunRayOpacity',
        0,
        minimum: 0,
        maximum: 1,
      ),
      dateEnabled: _readBool(json, 'dateEnabled', false),
      dateText: _readString(json, 'dateText', ''),
      dateStyleId: _readString(json, 'dateStyleId', 'orange_camera'),
      datePositionX: _readDouble(
        json,
        'datePositionX',
        0.92,
        minimum: 0,
        maximum: 1,
      ),
      datePositionY: _readDouble(
        json,
        'datePositionY',
        0.92,
        minimum: 0,
        maximum: 1,
      ),
      frameId: _readNullableString(json, 'frameId'),
      frameOpacity: _readDouble(
        json,
        'frameOpacity',
        1,
        minimum: 0,
        maximum: 1,
      ),
      cropRatio: _readString(json, 'cropRatio', 'original'),
      rotation: _readInt(json, 'rotation', 0, minimum: 0, maximum: 359),
    );
  }

  factory EditRecipe.fromJsonString(String jsonString) {
    if (jsonString.trim().isEmpty) {
      return EditRecipe.initial();
    }

    try {
      final Object? decoded = jsonDecode(jsonString);

      if (decoded is! Map) {
        return EditRecipe.initial();
      }

      return EditRecipe.fromJson(Map<String, dynamic>.from(decoded));
    } catch (_) {
      // Eski veya bozulmuş JSON uygulamayı çökertmesin.
      return EditRecipe.initial();
    }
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
      'scratchId': scratchId,
      'scratchOpacity': scratchOpacity,
      'lightLeakId': lightLeakId,
      'lightLeakOpacity': lightLeakOpacity,
      'lightLeakRotation': lightLeakRotation,
      'lightLeakScale': lightLeakScale,
      'lightLeakOffsetX': lightLeakOffsetX,
      'lightLeakOffsetY': lightLeakOffsetY,
      'sunRayId': sunRayId,
      'sunRayOpacity': sunRayOpacity,
      'dateEnabled': dateEnabled,
      'dateText': dateText,
      'dateStyleId': dateStyleId,
      'datePositionX': datePositionX,
      'datePositionY': datePositionY,
      'frameId': frameId,
      'frameOpacity': frameOpacity,
      'cropRatio': cropRatio,
      'rotation': rotation,
    };
  }

  String toJsonString() {
    return jsonEncode(toJson());
  }

  EditRecipe copyWith({
    int? version,
    Object? presetId = _unsetRecipeValue,
    double? brightness,
    double? contrast,
    double? saturation,
    double? warmth,
    double? fade,
    double? grainAmount,
    double? vignetteAmount,
    Object? dustId = _unsetRecipeValue,
    double? dustOpacity,
    Object? scratchId = _unsetRecipeValue,
    double? scratchOpacity,
    Object? lightLeakId = _unsetRecipeValue,
    double? lightLeakOpacity,
    double? lightLeakRotation,
    double? lightLeakScale,
    double? lightLeakOffsetX,
    double? lightLeakOffsetY,
    Object? sunRayId = _unsetRecipeValue,
    double? sunRayOpacity,
    bool? dateEnabled,
    String? dateText,
    String? dateStyleId,
    double? datePositionX,
    double? datePositionY,
    Object? frameId = _unsetRecipeValue,
    double? frameOpacity,
    String? cropRatio,
    int? rotation,
  }) {
    return EditRecipe(
      version: version ?? this.version,
      presetId: identical(presetId, _unsetRecipeValue)
          ? this.presetId
          : presetId as String?,
      brightness: brightness ?? this.brightness,
      contrast: contrast ?? this.contrast,
      saturation: saturation ?? this.saturation,
      warmth: warmth ?? this.warmth,
      fade: fade ?? this.fade,
      grainAmount: grainAmount ?? this.grainAmount,
      vignetteAmount: vignetteAmount ?? this.vignetteAmount,
      dustId: identical(dustId, _unsetRecipeValue)
          ? this.dustId
          : dustId as String?,
      dustOpacity: dustOpacity ?? this.dustOpacity,
      scratchId: identical(scratchId, _unsetRecipeValue)
          ? this.scratchId
          : scratchId as String?,
      scratchOpacity: scratchOpacity ?? this.scratchOpacity,
      lightLeakId: identical(lightLeakId, _unsetRecipeValue)
          ? this.lightLeakId
          : lightLeakId as String?,
      lightLeakOpacity: lightLeakOpacity ?? this.lightLeakOpacity,
      lightLeakRotation: lightLeakRotation ?? this.lightLeakRotation,
      lightLeakScale: lightLeakScale ?? this.lightLeakScale,
      lightLeakOffsetX: lightLeakOffsetX ?? this.lightLeakOffsetX,
      lightLeakOffsetY: lightLeakOffsetY ?? this.lightLeakOffsetY,
      sunRayId: identical(sunRayId, _unsetRecipeValue)
          ? this.sunRayId
          : sunRayId as String?,
      sunRayOpacity: sunRayOpacity ?? this.sunRayOpacity,
      dateEnabled: dateEnabled ?? this.dateEnabled,
      dateText: dateText ?? this.dateText,
      dateStyleId: dateStyleId ?? this.dateStyleId,
      datePositionX: datePositionX ?? this.datePositionX,
      datePositionY: datePositionY ?? this.datePositionY,
      frameId: identical(frameId, _unsetRecipeValue)
          ? this.frameId
          : frameId as String?,
      frameOpacity: frameOpacity ?? this.frameOpacity,
      cropRatio: cropRatio ?? this.cropRatio,
      rotation: rotation ?? this.rotation,
    );
  }
}

double _readDouble(
  Map<String, dynamic> json,
  String key,
  double defaultValue, {
  required double minimum,
  required double maximum,
}) {
  final Object? rawValue = json[key];

  final double? parsedValue = switch (rawValue) {
    num value => value.toDouble(),
    String value => double.tryParse(value),
    _ => null,
  };

  return (parsedValue ?? defaultValue).clamp(minimum, maximum).toDouble();
}

int _readInt(
  Map<String, dynamic> json,
  String key,
  int defaultValue, {
  required int minimum,
  required int maximum,
}) {
  final Object? rawValue = json[key];

  final int? parsedValue = switch (rawValue) {
    int value => value,
    num value => value.round(),
    String value => int.tryParse(value),
    _ => null,
  };

  return (parsedValue ?? defaultValue).clamp(minimum, maximum);
}

bool _readBool(Map<String, dynamic> json, String key, bool defaultValue) {
  final Object? rawValue = json[key];

  if (rawValue is bool) {
    return rawValue;
  }

  if (rawValue is String) {
    return rawValue.toLowerCase() == 'true';
  }

  return defaultValue;
}

String _readString(Map<String, dynamic> json, String key, String defaultValue) {
  final Object? rawValue = json[key];

  if (rawValue is! String) {
    return defaultValue;
  }

  return rawValue;
}

String? _readNullableString(Map<String, dynamic> json, String key) {
  final Object? rawValue = json[key];

  if (rawValue is! String || rawValue.trim().isEmpty) {
    return null;
  }

  return rawValue;
}
