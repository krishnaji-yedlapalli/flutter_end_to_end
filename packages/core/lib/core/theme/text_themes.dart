import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../extensions/responsive_theme_extension.dart';

/// Builds the app's [TextTheme] from a [ColorScheme] and a
/// [ResponsiveThemeExtension].
///
/// Colors come from `colorScheme.onSurface` so the same code produces legible
/// text under either brightness, and sizes come from the passed [scale] rather
/// than from `DeviceConfiguration` directly, keeping one scaling path.
class AppTextThemes {
  const AppTextThemes._();

  // Unscaled base sizes per text role.
  static const double _displayLarge = 32;
  static const double _displayMedium = 28;
  static const double _displaySmall = 24;
  static const double _headlineLarge = 22;
  static const double _headlineMedium = 20;
  static const double _headlineSmall = 18;
  static const double _titleLarge = 16;
  static const double _titleMedium = 14;
  static const double _titleSmall = 12;
  static const double _bodyLarge = 16;
  static const double _bodyMedium = 14;
  static const double _bodySmall = 12;

  static TextTheme build({
    required ColorScheme colorScheme,
    required ResponsiveThemeExtension scale,
  }) {
    final Color onSurface = colorScheme.onSurface;

    double display(double size) => size * scale.displayScale;
    double headline(double size) => size * scale.headlineScale;
    double body(double size) => size * scale.bodyScale;

    return TextTheme(
      displayLarge: TextStyle(
        fontSize: display(_displayLarge),
        fontWeight: FontWeight.bold,
        color: onSurface,
      ),
      displayMedium: TextStyle(
        fontSize: display(_displayMedium),
        fontWeight: FontWeight.bold,
        color: onSurface,
      ),
      displaySmall: TextStyle(
        fontSize: display(_displaySmall),
        fontWeight: FontWeight.bold,
        color: onSurface,
      ),
      headlineLarge: TextStyle(
        fontSize: headline(_headlineLarge),
        fontWeight: FontWeight.w600,
        color: onSurface,
      ),
      headlineMedium: TextStyle(
        fontSize: headline(_headlineMedium),
        fontWeight: FontWeight.w600,
        color: onSurface,
      ),
      headlineSmall: TextStyle(
        fontSize: headline(_headlineSmall),
        fontWeight: FontWeight.w600,
        color: onSurface,
      ),
      titleLarge: GoogleFonts.nunito(
        fontSize: body(_titleLarge),
        fontWeight: FontWeight.bold,
        color: onSurface,
      ),
      titleMedium: GoogleFonts.kanit(
        fontSize: body(_titleMedium),
        fontWeight: FontWeight.bold,
        color: onSurface,
      ),
      titleSmall: GoogleFonts.kanit(
        fontSize: body(_titleSmall),
        fontWeight: FontWeight.bold,
        color: onSurface,
      ),
      bodyLarge: TextStyle(
        fontSize: body(_bodyLarge),
        fontWeight: FontWeight.normal,
        color: onSurface,
      ),
      bodyMedium: GoogleFonts.dmSans(
        fontSize: body(_bodyMedium),
        fontWeight: FontWeight.normal,
        color: onSurface,
      ),
      bodySmall: TextStyle(
        fontSize: body(_bodySmall),
        fontWeight: FontWeight.normal,
        color: onSurface,
      ),
    );
  }
}
