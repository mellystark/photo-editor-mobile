import 'package:flutter/material.dart';

enum LightLeakShape { radial, linear }

/// Kodla üretilecek bir ışık sızıntısı veya film yanığı tanımı.
class LightLeakStyle {
  const LightLeakStyle({
    required this.id,
    required this.name,
    required this.shape,
    required this.colors,
    required this.stops,
    required this.begin,
    required this.end,
    required this.widthFactor,
    required this.heightFactor,
    required this.blurSigma,
    required this.defaultOpacity,
    required this.defaultScale,
    required this.defaultRotation,
    required this.defaultOffsetX,
    required this.defaultOffsetY,
  });

  final String id;
  final String name;
  final LightLeakShape shape;

  final List<Color> colors;
  final List<double> stops;

  /// Linear gradient yönü için kullanılır.
  final Alignment begin;
  final Alignment end;

  /// Fotoğrafın uzun kenarına göre efekt boyutu.
  final double widthFactor;
  final double heightFactor;

  final double blurSigma;

  final double defaultOpacity;
  final double defaultScale;
  final double defaultRotation;
  final double defaultOffsetX;
  final double defaultOffsetY;
}

const List<LightLeakStyle> builtInLightLeakStyles = [
  LightLeakStyle(
    id: 'red_left',
    name: 'Kırmızı Sol',
    shape: LightLeakShape.radial,
    colors: [
      Color(0xD9FF2600),
      Color(0xA6FF4D00),
      Color(0x4DFF9800),
      Color(0x00FFB74D),
    ],
    stops: [0, 0.25, 0.64, 1],
    begin: Alignment.centerLeft,
    end: Alignment.centerRight,
    widthFactor: 1.20,
    heightFactor: 1.65,
    blurSigma: 34,
    defaultOpacity: 0.52,
    defaultScale: 1,
    defaultRotation: -10,
    defaultOffsetX: 0.05,
    defaultOffsetY: 0.48,
  ),
  LightLeakStyle(
    id: 'orange_right',
    name: 'Turuncu Sağ',
    shape: LightLeakShape.radial,
    colors: [
      Color(0xD9FF6D00),
      Color(0x99FF9800),
      Color(0x40FFD54F),
      Color(0x00FFF59D),
    ],
    stops: [0, 0.28, 0.67, 1],
    begin: Alignment.centerRight,
    end: Alignment.centerLeft,
    widthFactor: 1.25,
    heightFactor: 1.70,
    blurSigma: 38,
    defaultOpacity: 0.50,
    defaultScale: 1,
    defaultRotation: 12,
    defaultOffsetX: 0.95,
    defaultOffsetY: 0.50,
  ),
  LightLeakStyle(
    id: 'golden_bottom',
    name: 'Altın Alt',
    shape: LightLeakShape.linear,
    colors: [
      Color(0x00FFD54F),
      Color(0x55FFD54F),
      Color(0xB3FF8F00),
      Color(0x00FF5722),
    ],
    stops: [0, 0.30, 0.70, 1],
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    widthFactor: 1.80,
    heightFactor: 0.72,
    blurSigma: 28,
    defaultOpacity: 0.48,
    defaultScale: 1.15,
    defaultRotation: 0,
    defaultOffsetX: 0.50,
    defaultOffsetY: 0.90,
  ),
  LightLeakStyle(
    id: 'white_flash',
    name: 'Beyaz Flaş',
    shape: LightLeakShape.radial,
    colors: [
      Color(0xE6FFFFFF),
      Color(0x99FFFDE7),
      Color(0x33FFF8E1),
      Color(0x00FFFFFF),
    ],
    stops: [0, 0.20, 0.60, 1],
    begin: Alignment.center,
    end: Alignment.center,
    widthFactor: 0.95,
    heightFactor: 0.95,
    blurSigma: 42,
    defaultOpacity: 0.34,
    defaultScale: 1,
    defaultRotation: 0,
    defaultOffsetX: 0.25,
    defaultOffsetY: 0.22,
  ),
  LightLeakStyle(
    id: 'film_burn_bottom',
    name: 'Film Yanığı',
    shape: LightLeakShape.linear,
    colors: [
      Color(0x00FF1744),
      Color(0x66FF3D00),
      Color(0xCCFF9100),
      Color(0x77FFF176),
      Color(0x00FFFFFF),
    ],
    stops: [0, 0.25, 0.52, 0.76, 1],
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    widthFactor: 2,
    heightFactor: 0.65,
    blurSigma: 30,
    defaultOpacity: 0.58,
    defaultScale: 1.10,
    defaultRotation: -4,
    defaultOffsetX: 0.50,
    defaultOffsetY: 0.94,
  ),
  LightLeakStyle(
    id: 'magenta_edge',
    name: 'Mor Kenar',
    shape: LightLeakShape.radial,
    colors: [
      Color(0xCCFF007A),
      Color(0x884D1BFF),
      Color(0x335E35B1),
      Color(0x00000000),
    ],
    stops: [0, 0.30, 0.68, 1],
    begin: Alignment.centerLeft,
    end: Alignment.centerRight,
    widthFactor: 1.10,
    heightFactor: 1.55,
    blurSigma: 40,
    defaultOpacity: 0.42,
    defaultScale: 1,
    defaultRotation: 18,
    defaultOffsetX: 0.08,
    defaultOffsetY: 0.35,
  ),
];

LightLeakStyle? findLightLeakStyle(String? id) {
  if (id == null) {
    return null;
  }

  for (final LightLeakStyle style in builtInLightLeakStyles) {
    if (style.id == id) {
      return style;
    }
  }

  return null;
}
