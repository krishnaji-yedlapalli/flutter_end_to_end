import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class ButtonThemes {
  const ButtonThemes._();

  static const double _hoveredElevation = 5.0;
  static const double _restingElevation = 3.0;

  /// Alpha applied to `onSurface` for disabled content.
  static const double _disabledAlpha = 0.38;

  static ElevatedButtonThemeData elevatedButtonTheme(ColorScheme colorScheme) {
    final Color disabled =
        colorScheme.onSurface.withValues(alpha: _disabledAlpha);

    return ElevatedButtonThemeData(
      style: ButtonStyle(
        elevation: WidgetStateProperty.resolveWith((states) {
          return states.contains(WidgetState.hovered)
              ? _hoveredElevation
              : _restingElevation;
        }),
        backgroundColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.disabled)) return disabled;
          if (states.contains(WidgetState.hovered)) return colorScheme.onPrimary;
          return colorScheme.primary;
        }),
        foregroundColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.disabled)) return colorScheme.surface;
          if (states.contains(WidgetState.hovered)) return colorScheme.primary;
          return colorScheme.onPrimary;
        }),
        shadowColor: WidgetStateProperty.all<Color>(colorScheme.shadow),
        textStyle: WidgetStateProperty.all(
          GoogleFonts.prompt(fontWeight: FontWeight.w600),
        ),
      ),
    );
  }

  static TextButtonThemeData textButtonTheme(ColorScheme colorScheme) {
    return TextButtonThemeData(
      style: ButtonStyle(
        shadowColor: WidgetStateProperty.all<Color>(colorScheme.shadow),
        foregroundColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.disabled)) {
            return colorScheme.onPrimary.withValues(alpha: _disabledAlpha);
          }
          return colorScheme.onPrimary;
        }),
      ),
    );
  }
}
