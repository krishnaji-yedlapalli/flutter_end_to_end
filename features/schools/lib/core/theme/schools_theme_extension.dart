import 'package:flutter/material.dart';

/// Semantic colors owned by the Schools feature.
///
/// These are roles Material's [ColorScheme] has no slot for — "this control
/// edits", "this control destroys", "this is a section heading" — so they live
/// here rather than being forced into a core slot. Values are derived from the
/// ambient scheme, which is what makes them correct in both brightnesses; the
/// feature previously hardcoded `Colors.blue`/`red`/`orange`, which were only
/// ever legible in light mode.
@immutable
class SchoolsThemeExtension extends ThemeExtension<SchoolsThemeExtension> {
  const SchoolsThemeExtension({
    required this.editAction,
    required this.destructiveAction,
    required this.sectionHeading,
  });

  /// Derives the tokens from [base]. Called by `SchoolsThemeModule`.
  factory SchoolsThemeExtension.fromBase(ThemeData base) {
    final ColorScheme colorScheme = base.colorScheme;

    return SchoolsThemeExtension(
      editAction: colorScheme.primary,
      destructiveAction: colorScheme.error,
      sectionHeading: colorScheme.tertiary,
    );
  }

  /// Edit and other constructive affordances.
  final Color editAction;

  /// Delete and other destructive affordances.
  final Color destructiveAction;

  /// Accent for in-page section headings.
  final Color sectionHeading;

  /// The registered tokens, or scheme-derived defaults when no
  /// `FeatureThemeScope` is mounted above this context.
  ///
  /// Falling back to [SchoolsThemeExtension.fromBase] rather than a const
  /// literal keeps the degraded path brightness-correct and avoids baking
  /// hardcoded colors into the feature.
  static SchoolsThemeExtension of(BuildContext context) {
    final ThemeData theme = Theme.of(context);

    return theme.extension<SchoolsThemeExtension>() ??
        SchoolsThemeExtension.fromBase(theme);
  }

  @override
  SchoolsThemeExtension copyWith({
    Color? editAction,
    Color? destructiveAction,
    Color? sectionHeading,
  }) {
    return SchoolsThemeExtension(
      editAction: editAction ?? this.editAction,
      destructiveAction: destructiveAction ?? this.destructiveAction,
      sectionHeading: sectionHeading ?? this.sectionHeading,
    );
  }

  @override
  SchoolsThemeExtension lerp(
    ThemeExtension<SchoolsThemeExtension>? other,
    double t,
  ) {
    if (other is! SchoolsThemeExtension) return this;

    return SchoolsThemeExtension(
      editAction: Color.lerp(editAction, other.editAction, t)!,
      destructiveAction:
          Color.lerp(destructiveAction, other.destructiveAction, t)!,
      sectionHeading: Color.lerp(sectionHeading, other.sectionHeading, t)!,
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;

    return other is SchoolsThemeExtension &&
        other.editAction == editAction &&
        other.destructiveAction == destructiveAction &&
        other.sectionHeading == sectionHeading;
  }

  @override
  int get hashCode => Object.hash(editAction, destructiveAction, sectionHeading);

  @override
  String toString() => 'SchoolsThemeExtension(editAction: $editAction, '
      'destructiveAction: $destructiveAction, '
      'sectionHeading: $sectionHeading)';
}
