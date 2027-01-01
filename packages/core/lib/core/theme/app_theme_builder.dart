import 'package:app_core/core/environment/environment.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../extensions/responsive_theme_extension.dart';
import 'color_schemes.dart';
import 'component_themes/app_bar_theme.dart';
import 'component_themes/button_themes.dart';
import 'component_themes/card_theme.dart';
import 'component_themes/data_table_theme.dart';
import 'component_themes/navigation_theme.dart';
import 'component_themes/other_themes.dart';
import 'text_themes.dart';

/// Assembles the complete [ThemeData] for a given [Brightness].
///
/// Light and dark are the same code path, which is what keeps them at parity:
/// adding a component theme here adds it to both brightnesses at once. Every
/// component factory receives the resolved [ColorScheme], so none of them carry
/// hardcoded light-mode colors.
class AppThemeBuilder {
  const AppThemeBuilder._();

  static ThemeData build({
    required Brightness brightness,
    Color? seedColor,
  }) {
    final ColorScheme colorScheme = AppColorSchemes.forBrightness(
      brightness,
      seedColor: seedColor,
    );

    // Built once and shared: the TextTheme is sized with this scale and the
    // same instance is registered on the theme for widgets to read back.
    final ResponsiveThemeExtension scale = ResponsiveThemeExtension.fromDevice();

    final TextTheme textTheme = AppTextThemes.build(
      colorScheme: colorScheme,
      scale: scale,
    );

    return ThemeData(
      brightness: brightness,
      colorScheme: colorScheme,
      fontFamily: GoogleFonts.openSans().fontFamily,
      hoverColor: Environment().configuration.hoverColor ??
          colorScheme.primaryContainer,
      dividerColor: colorScheme.outlineVariant,

      // Component themes — kept in sync across both brightnesses by construction.
      textTheme: textTheme,
      iconTheme: OtherThemes.iconTheme(colorScheme),
      appBarTheme: AppBarThemes.appBarTheme(colorScheme),
      cardTheme: CardThemes.cardTheme(colorScheme),
      elevatedButtonTheme: ButtonThemes.elevatedButtonTheme(colorScheme),
      textButtonTheme: ButtonThemes.textButtonTheme(colorScheme),
      navigationRailTheme: NavigationThemes.navigationRailTheme(colorScheme),
      dialogTheme: OtherThemes.dialogTheme(colorScheme),
      snackBarTheme: OtherThemes.snackBarTheme(colorScheme, textTheme),
      bannerTheme: OtherThemes.bannerTheme(colorScheme, textTheme),
      dataTableTheme: DataTableThemes.dataTableTheme(colorScheme),
      dropdownMenuTheme: OtherThemes.dropdownMenuTheme(colorScheme),

      extensions: [scale],
      useMaterial3: true,
    );
  }
}
