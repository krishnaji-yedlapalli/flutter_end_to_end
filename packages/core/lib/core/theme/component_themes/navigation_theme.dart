import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class NavigationThemes {
  const NavigationThemes._();

  static NavigationRailThemeData navigationRailTheme(ColorScheme colorScheme) {
    return NavigationRailThemeData(
      backgroundColor: colorScheme.surface,
      elevation: 5,
      useIndicator: true,
      indicatorColor: colorScheme.secondaryContainer,
      indicatorShape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(100),
      ),
      selectedIconTheme: IconThemeData(
        color: colorScheme.onSecondaryContainer,
        weight: 100,
      ),
      selectedLabelTextStyle: GoogleFonts.robotoSlab(
        color: colorScheme.onSecondaryContainer,
        fontWeight: FontWeight.bold,
      ),
      unselectedLabelTextStyle: GoogleFonts.robotoSlab(
        color: colorScheme.onSurfaceVariant,
      ),
    );
  }
}
