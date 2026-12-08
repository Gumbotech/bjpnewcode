// DesignBoxConsulting (bjpnewcode)
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

/// Centralized font configuration backed by `google_fonts`.
class AppFonts {
  static const String defaultPosterFont = 'Poppins';

  static const List<String> posterFontFamilies = [
    'Poppins',
    'Hind',
    'Nunito',
    'Noto Sans Devanagari',
    'Noto Sans Telugu',
    'Kalam',
  ];

  static const Map<String, String> _legacyMapping = {
    'Work-Sans': 'Poppins',
    'Work Sans': 'Poppins',
    'Mukta': 'Hind',
    'Arya': 'Kalam',
    'Baloo2': 'Nunito',
    'Baloo 2': 'Nunito',
    'Anek': 'Noto Sans Devanagari',
    'AnekTelugu': 'Noto Sans Telugu',
    'Anek Telugu': 'Noto Sans Telugu',
    'Yantramanav': 'Hind',
    'Noto Sans': 'Noto Sans Devanagari',
  };

  /// Maps any legacy bundled font key to a supported Google Font family name.
  static String normalizeFontFamily(String? raw) {
    if (raw == null || raw.isEmpty) return defaultPosterFont;
    if (posterFontFamilies.contains(raw)) return raw;
    return _legacyMapping[raw] ?? defaultPosterFont;
  }

  /// Returns a [TextStyle] rendered via `google_fonts` with safe normalization.
  static TextStyle getTextStyle(
    String? fontFamily, {
    double? fontSize,
    FontWeight? fontWeight,
    Color? color,
    double? height,
    TextLeadingDistribution? leadingDistribution,
  }) {
    final resolved = normalizeFontFamily(fontFamily);
    return GoogleFonts.getFont(
      resolved,
      fontSize: fontSize,
      fontWeight: fontWeight,
      color: color,
      height: height,
    ).copyWith(
      leadingDistribution: leadingDistribution,
    );
  }
}
