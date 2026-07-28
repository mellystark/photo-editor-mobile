import 'package:flutter/material.dart';

class DateStampStyle {
  const DateStampStyle({
    required this.id,
    required this.name,
    required this.textColor,
    required this.backgroundColor,
    required this.borderColor,
    required this.borderWidth,
    required this.fontWeight,
    required this.letterSpacing,
    required this.fontScale,
    required this.rotationDegrees,
    required this.horizontalPadding,
    required this.verticalPadding,
    required this.borderRadius,
    required this.shadowColor,
    required this.shadowBlurRadius,
    required this.shadowOffset,
  });

  final String id;
  final String name;

  final Color textColor;
  final Color? backgroundColor;
  final Color? borderColor;

  final double borderWidth;
  final FontWeight fontWeight;
  final double letterSpacing;

  /// Fotoğrafın kısa kenarına göre yazı büyüklüğü.
  final double fontScale;

  final double rotationDegrees;

  final double horizontalPadding;
  final double verticalPadding;
  final double borderRadius;

  final Color? shadowColor;
  final double shadowBlurRadius;
  final Offset shadowOffset;

  TextStyle createTextStyle(double fontSize) {
    return TextStyle(
      color: textColor,
      fontSize: fontSize,
      fontWeight: fontWeight,
      letterSpacing: letterSpacing,
      height: 1,
      fontFeatures: const [FontFeature.tabularFigures()],
      shadows: shadowColor == null
          ? null
          : [
              Shadow(
                color: shadowColor!,
                blurRadius: shadowBlurRadius,
                offset: shadowOffset,
              ),
            ],
    );
  }

  BoxDecoration createDecoration() {
    return BoxDecoration(
      color: backgroundColor,
      borderRadius: BorderRadius.circular(borderRadius),
      border: borderColor == null || borderWidth <= 0
          ? null
          : Border.all(color: borderColor!, width: borderWidth),
    );
  }
}

const List<DateStampStyle> builtInDateStampStyles = [
  DateStampStyle(
    id: 'orange_camera',
    name: 'Turuncu',
    textColor: Color(0xFFFF8C21),
    backgroundColor: null,
    borderColor: null,
    borderWidth: 0,
    fontWeight: FontWeight.w700,
    letterSpacing: 1.7,
    fontScale: 0.047,
    rotationDegrees: 0,
    horizontalPadding: 5,
    verticalPadding: 3,
    borderRadius: 0,
    shadowColor: Color(0xCC4A1400),
    shadowBlurRadius: 2,
    shadowOffset: Offset(1, 1),
  ),
  DateStampStyle(
    id: 'red_compact',
    name: 'Kırmızı',
    textColor: Color(0xFFFF3B30),
    backgroundColor: null,
    borderColor: null,
    borderWidth: 0,
    fontWeight: FontWeight.w800,
    letterSpacing: 1.4,
    fontScale: 0.047,
    rotationDegrees: 0,
    horizontalPadding: 5,
    verticalPadding: 3,
    borderRadius: 0,
    shadowColor: Color(0xCC420000),
    shadowBlurRadius: 2,
    shadowOffset: Offset(1, 1),
  ),
  DateStampStyle(
    id: 'white_classic',
    name: 'Klasik',
    textColor: Colors.white,
    backgroundColor: Color(0x73000000),
    borderColor: Color(0x66FFFFFF),
    borderWidth: 1,
    fontWeight: FontWeight.w600,
    letterSpacing: 1.2,
    fontScale: 0.044,
    rotationDegrees: 0,
    horizontalPadding: 8,
    verticalPadding: 5,
    borderRadius: 3,
    shadowColor: Colors.black,
    shadowBlurRadius: 3,
    shadowOffset: Offset(1, 1),
  ),
  DateStampStyle(
    id: 'green_camcorder',
    name: 'Kamera',
    textColor: Color(0xFF76FF6A),
    backgroundColor: Color(0x8A001400),
    borderColor: Color(0x8076FF6A),
    borderWidth: 1,
    fontWeight: FontWeight.w700,
    letterSpacing: 1,
    fontScale: 0.041,
    rotationDegrees: 0,
    horizontalPadding: 8,
    verticalPadding: 5,
    borderRadius: 2,
    shadowColor: Color(0xFF001A00),
    shadowBlurRadius: 2,
    shadowOffset: Offset(1, 1),
  ),
  DateStampStyle(
    id: 'black_label',
    name: 'Etiket',
    textColor: Color(0xFF1B1610),
    backgroundColor: Color(0xFFEADCBF),
    borderColor: Color(0xFF6B5A43),
    borderWidth: 1,
    fontWeight: FontWeight.w700,
    letterSpacing: 0.8,
    fontScale: 0.041,
    rotationDegrees: -2,
    horizontalPadding: 10,
    verticalPadding: 6,
    borderRadius: 2,
    shadowColor: Color(0x88000000),
    shadowBlurRadius: 4,
    shadowOffset: Offset(2, 2),
  ),
  DateStampStyle(
    id: 'yellow_90s',
    name: '90’lar',
    textColor: Color(0xFFFFE14A),
    backgroundColor: null,
    borderColor: null,
    borderWidth: 0,
    fontWeight: FontWeight.w800,
    letterSpacing: 1.5,
    fontScale: 0.046,
    rotationDegrees: 1,
    horizontalPadding: 5,
    verticalPadding: 3,
    borderRadius: 0,
    shadowColor: Color(0xDD4A3200),
    shadowBlurRadius: 2,
    shadowOffset: Offset(1, 1),
  ),
];

DateStampStyle findDateStampStyle(String? id) {
  for (final DateStampStyle style in builtInDateStampStyles) {
    if (style.id == id) {
      return style;
    }
  }

  return builtInDateStampStyles.first;
}

String formatAnalogDate(DateTime date) {
  String twoDigits(int value) {
    return value.toString().padLeft(2, '0');
  }

  final String day = twoDigits(date.day);
  final String month = twoDigits(date.month);
  final String shortYear = twoDigits(date.year % 100);

  return "$day $month '$shortYear";
}

String formatAnalogDateTime(DateTime date, {required bool includeTime}) {
  final String dateText = formatAnalogDate(date);
  if (!includeTime) return dateText;
  String twoDigits(int value) => value.toString().padLeft(2, '0');
  return '$dateText ${twoDigits(date.hour)}:${twoDigits(date.minute)}';
}

String normalizeDateStampText(String value) {
  final String singleLine = value.replaceAll(RegExp(r'[\r\n]+'), ' ');

  if (singleLine.length <= 24) {
    return singleLine;
  }

  return singleLine.substring(0, 24);
}
