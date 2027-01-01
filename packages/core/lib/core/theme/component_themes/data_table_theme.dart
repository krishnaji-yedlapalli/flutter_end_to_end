import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class DataTableThemes {
  const DataTableThemes._();

  static DataTableThemeData dataTableTheme(ColorScheme colorScheme) {
    return DataTableThemeData(
      decoration: BoxDecoration(
        color: colorScheme.surfaceContainerHighest,
        borderRadius: const BorderRadius.all(Radius.circular(10)),
      ),
      dataRowColor: WidgetStateProperty.resolveWith((states) {
        if (states.contains(WidgetState.disabled)) {
          return colorScheme.surfaceContainerLowest;
        }
        if (states.contains(WidgetState.hovered)) {
          return colorScheme.surfaceContainerHigh;
        }
        return colorScheme.surface;
      }),
      headingRowColor: WidgetStateProperty.resolveWith((states) {
        if (states.contains(WidgetState.hovered)) {
          return colorScheme.primary;
        }
        return colorScheme.primaryContainer;
      }),
      dataTextStyle: GoogleFonts.abhayaLibre(
        color: colorScheme.onSurface,
      ),
      headingTextStyle: GoogleFonts.aBeeZee(
        fontWeight: FontWeight.bold,
        color: colorScheme.onPrimaryContainer,
      ),
    );
  }
}
