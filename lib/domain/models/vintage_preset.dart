import 'edit_recipe.dart';

/// Hazır vintage preset tanımı.
///
/// Preset yalnızca renk düzenleme ayarlarını değiştirir.
/// Tarih, çerçeve, light leak gibi diğer ayarları korur.
class VintagePreset {
  const VintagePreset({
    required this.id,
    required this.name,
    required this.brightness,
    required this.contrast,
    required this.saturation,
    required this.warmth,
    required this.fade,
  });

  /// Orijinal seçeneğinde null kullanılır.
  final String? id;

  final String name;

  /// -1.0 ile 1.0 arasında.
  final double brightness;
  final double contrast;
  final double saturation;
  final double warmth;

  /// 0.0 ile 1.0 arasında.
  final double fade;

  /// Preseti mevcut düzenleme tarifine uygular.
  ///
  /// Gelecekte ekleyeceğimiz tarih, çerçeve ve film
  /// efektleri bu işlem sırasında kaybolmaz.
  EditRecipe applyTo(EditRecipe currentRecipe) {
    return currentRecipe.copyWith(
      presetId: id,
      brightness: brightness,
      contrast: contrast,
      saturation: saturation,
      warmth: warmth,
      fade: fade,
    );
  }
}

/// İlk sürümde kullanılacak hazır presetler.
///
/// İlk öğe her zaman Orijinal olmalıdır.
const List<VintagePreset> builtInVintagePresets = [
  VintagePreset(
    id: null,
    name: 'Orijinal',
    brightness: 0,
    contrast: 0,
    saturation: 0,
    warmth: 0,
    fade: 0,
  ),
  VintagePreset(
    id: 'faded_memory',
    name: 'Faded Memory',
    brightness: 0.04,
    contrast: -0.14,
    saturation: -0.12,
    warmth: 0.12,
    fade: 0.30,
  ),
  VintagePreset(
    id: 'summer_98',
    name: 'Summer 98',
    brightness: 0.08,
    contrast: -0.04,
    saturation: 0.10,
    warmth: 0.24,
    fade: 0.15,
  ),
  VintagePreset(
    id: 'disposable_flash',
    name: 'Disposable',
    brightness: 0.12,
    contrast: 0.22,
    saturation: -0.02,
    warmth: -0.04,
    fade: 0.05,
  ),
  VintagePreset(
    id: 'dusty_afternoon',
    name: 'Dusty Day',
    brightness: 0.03,
    contrast: -0.08,
    saturation: -0.18,
    warmth: 0.30,
    fade: 0.24,
  ),
  VintagePreset(
    id: 'old_cinema',
    name: 'Old Cinema',
    brightness: -0.02,
    contrast: 0.10,
    saturation: -0.35,
    warmth: 0.16,
    fade: 0.22,
  ),
  VintagePreset(
    id: 'cold_archive',
    name: 'Cold Archive',
    brightness: 0.02,
    contrast: 0.06,
    saturation: -0.20,
    warmth: -0.30,
    fade: 0.18,
  ),
  VintagePreset(
    id: 'golden_hour',
    name: 'Golden Hour',
    brightness: 0.07,
    contrast: 0.06,
    saturation: 0.08,
    warmth: 0.34,
    fade: 0.12,
  ),
  VintagePreset(
    id: 'night_film',
    name: 'Night Film',
    brightness: -0.12,
    contrast: 0.20,
    saturation: -0.06,
    warmth: -0.14,
    fade: 0.08,
  ),
  VintagePreset(
    id: 'monochrome_1964',
    name: 'Mono 1964',
    brightness: 0.02,
    contrast: 0.18,
    saturation: -1,
    warmth: 0.02,
    fade: 0.16,
  ),
  VintagePreset(
    id: 'soft_polaroid',
    name: 'Soft Polaroid',
    brightness: 0.10,
    contrast: -0.18,
    saturation: -0.08,
    warmth: 0.18,
    fade: 0.32,
  ),
  VintagePreset(
    id: 'early_digital',
    name: 'Early Digital',
    brightness: 0.04,
    contrast: 0.12,
    saturation: 0.20,
    warmth: -0.06,
    fade: 0.04,
  ),
];
