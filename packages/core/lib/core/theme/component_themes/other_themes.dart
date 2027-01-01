import 'package:flutter/material.dart';

class OtherThemes {
  const OtherThemes._();

  /// Accent-colored icons. `tertiary` is seeded from the flavor color and is
  /// the scheme slot that replaces the former hardcoded orange.
  static IconThemeData iconTheme(ColorScheme colorScheme) {
    return IconThemeData(
      color: colorScheme.tertiary,
      fill: 0.0,
      opacity: 1.0,
      weight: 100,
      opticalSize: 20,
      grade: 0,
    );
  }

  static DialogThemeData dialogTheme(ColorScheme colorScheme) {
    return DialogThemeData(
      backgroundColor: colorScheme.surfaceContainerHigh,
      surfaceTintColor: colorScheme.surfaceTint,
      iconColor: colorScheme.tertiary,
    );
  }

  /// Takes the already-built [textTheme] instead of a [BuildContext]; the
  /// previous version called `Theme.of(context)` while this theme was still
  /// under construction and therefore read the ancestor theme.
  static SnackBarThemeData snackBarTheme(
    ColorScheme colorScheme,
    TextTheme textTheme,
  ) {
    return SnackBarThemeData(
      backgroundColor: colorScheme.inverseSurface,
      actionTextColor: colorScheme.inversePrimary,
      contentTextStyle: textTheme.titleMedium?.apply(
        color: colorScheme.onInverseSurface,
      ),
    );
  }

  static MaterialBannerThemeData bannerTheme(
    ColorScheme colorScheme,
    TextTheme textTheme,
  ) {
    return MaterialBannerThemeData(
      backgroundColor: colorScheme.error,
      surfaceTintColor: colorScheme.surfaceTint,
      contentTextStyle: textTheme.titleMedium?.apply(
        color: colorScheme.onError,
      ),
      padding: const EdgeInsets.symmetric(vertical: 0, horizontal: 8),
      leadingPadding: EdgeInsets.zero,
      elevation: 5,
    );
  }

  static DropdownMenuThemeData dropdownMenuTheme(ColorScheme colorScheme) {
    return DropdownMenuThemeData(
      textStyle: TextStyle(
        fontWeight: FontWeight.w100,
        color: colorScheme.onSurface,
      ),
    );
  }
}
