import 'package:flutter/material.dart';

class AppBarThemes {
  const AppBarThemes._();

  /// Single brightness-aware app bar theme.
  ///
  /// The background tracks `colorScheme.primary`, which is seeded from the
  /// active flavor color, preserving the previous per-flavor app bar tint.
  static AppBarTheme appBarTheme(ColorScheme colorScheme) {
    return AppBarTheme(
      backgroundColor: colorScheme.primary,
      foregroundColor: colorScheme.onPrimary,
      surfaceTintColor: colorScheme.surfaceTint,
      shadowColor: colorScheme.shadow,
      elevation: 5,
    );
  }
}
