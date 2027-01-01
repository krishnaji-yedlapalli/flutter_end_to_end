import 'package:flutter/material.dart';

class CardThemes {
  const CardThemes._();

  static const EdgeInsets _margin = EdgeInsets.all(16);

  /// Single brightness-aware card theme.
  static CardThemeData cardTheme(ColorScheme colorScheme) {
    return CardThemeData(
      color: colorScheme.surfaceContainerLow,
      margin: _margin,
      shadowColor: colorScheme.shadow,
      surfaceTintColor: colorScheme.surfaceTint,
      elevation: 5,
    );
  }
}
