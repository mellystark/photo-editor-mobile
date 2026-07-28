import 'package:flutter/material.dart';

enum PhotoFrameKind { classicBorder, polaroid, film, squarePrint }

class PhotoFrameStyle {
  const PhotoFrameStyle({
    required this.id,
    required this.name,
    required this.kind,
    required this.primaryColor,
    required this.secondaryColor,
    required this.defaultOpacity,
    required this.borderFactor,
    required this.bottomFactor,
  });

  final String id;
  final String name;
  final PhotoFrameKind kind;

  final Color primaryColor;
  final Color secondaryColor;

  final double defaultOpacity;

  /// Fotoğrafın kısa kenarına göre çerçeve kalınlığı.
  final double borderFactor;

  /// Polaroid alt kenarının kısa kenara oranı.
  final double bottomFactor;
}

const List<PhotoFrameStyle> builtInPhotoFrameStyles = [
  PhotoFrameStyle(
    id: 'white_polaroid',
    name: 'Polaroid',
    kind: PhotoFrameKind.polaroid,
    primaryColor: Color(0xFFF7F5EF),
    secondaryColor: Color(0xFFCAC7BE),
    defaultOpacity: 1,
    borderFactor: 0.045,
    bottomFactor: 0.16,
  ),
  PhotoFrameStyle(
    id: 'cream_instant',
    name: 'Krem',
    kind: PhotoFrameKind.polaroid,
    primaryColor: Color(0xFFF0E3C2),
    secondaryColor: Color(0xFFB9A880),
    defaultOpacity: 1,
    borderFactor: 0.05,
    bottomFactor: 0.17,
  ),
  PhotoFrameStyle(
    id: 'black_film',
    name: 'Siyah Film',
    kind: PhotoFrameKind.film,
    primaryColor: Color(0xFF080808),
    secondaryColor: Color(0xFF292929),
    defaultOpacity: 1,
    borderFactor: 0.075,
    bottomFactor: 0,
  ),
  PhotoFrameStyle(
    id: 'classic_white',
    name: 'İnce Beyaz',
    kind: PhotoFrameKind.classicBorder,
    primaryColor: Colors.white,
    secondaryColor: Color(0x99FFFFFF),
    defaultOpacity: 0.92,
    borderFactor: 0.014,
    bottomFactor: 0,
  ),
  PhotoFrameStyle(
    id: 'classic_black',
    name: 'İnce Siyah',
    kind: PhotoFrameKind.classicBorder,
    primaryColor: Colors.black,
    secondaryColor: Color(0x99000000),
    defaultOpacity: 0.90,
    borderFactor: 0.014,
    bottomFactor: 0,
  ),
  PhotoFrameStyle(
    id: 'square_print',
    name: 'Kare Baskı',
    kind: PhotoFrameKind.squarePrint,
    primaryColor: Color(0xFFF8F6F0),
    secondaryColor: Color(0xFFBDB9AE),
    defaultOpacity: 1,
    borderFactor: 0.025,
    bottomFactor: 0,
  ),
];

PhotoFrameStyle? findPhotoFrameStyle(String? id) {
  if (id == null) {
    return null;
  }

  for (final PhotoFrameStyle style in builtInPhotoFrameStyles) {
    if (style.id == id) {
      return style;
    }
  }

  return null;
}
