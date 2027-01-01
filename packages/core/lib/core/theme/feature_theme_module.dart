import 'package:flutter/material.dart';

/// A package's contribution to the theme, applied to that package's subtree.
///
/// `app_core` has no dependency on any feature package, so this is a contract
/// only — the same arrangement as `FeatureRouteModule` for routing. Features
/// implement it, and the host registers the implementations.
///
/// Extend this class rather than implementing it: `implements` would force
/// every member to be redeclared, defeating the point of overriding only what
/// you need.
///
/// The common case contributes design tokens and nothing else:
///
/// ```dart
/// class SchoolsThemeModule extends FeatureThemeModule {
///   const SchoolsThemeModule();
///
///   /// `ThemeExtension` is F-bounded, so the explicit `<dynamic>` is required:
///   /// bare `ThemeExtension` instantiates to `ThemeExtension<ThemeExtension<dynamic>>`.
///   @override
///   List<ThemeExtension<dynamic>> extensionsFor(ThemeData base) =>
///       [SchoolsThemeExtension.fromBase(base)];
/// }
/// ```
abstract class FeatureThemeModule {
  const FeatureThemeModule();

  /// Design tokens this feature contributes to its own subtree.
  ///
  /// Derive values from [base] — usually `base.colorScheme` — rather than
  /// hardcoding colors, so the tokens resolve correctly under either
  /// brightness without the feature needing to know which is active.
  List<ThemeExtension<dynamic>> extensionsFor(ThemeData base) => const [];

  /// Opt-in escape hatch for replacing standard [ThemeData] slots.
  ///
  /// Prefer [extensionsFor]. Note that replacing `colorScheme` here does *not*
  /// retint the component themes `AppThemeBuilder` already built from the
  /// original scheme; to re-derive the whole theme from a different accent,
  /// return `AppThemeBuilder.build(brightness: base.brightness, seedColor: x)`.
  ThemeData overrides(ThemeData base) => base;

  /// Merges [extensionsFor] into [base], then applies [overrides].
  ///
  /// Contributions are appended after the inherited extensions, so a feature
  /// wins when it contributes the same extension type as the app theme.
  ThemeData apply(ThemeData base) {
    final List<ThemeExtension<dynamic>> contributed = extensionsFor(base);

    // `copyWith(extensions:)` replaces the whole map, so the inherited entries
    // must be carried over or `ResponsiveThemeExtension` is silently dropped
    // and `of(context)` starts returning its fallback inside the feature.
    //
    // `followedBy` rather than a `<ThemeExtension<dynamic>>[...]` literal:
    // `dynamic` violates `ThemeExtension`'s F-bound, so as a list-literal type
    // argument it normalizes to `ThemeExtension<ThemeExtension<dynamic>>` and
    // the spreads stop type-checking. Chaining the iterables instead lets the
    // element type flow from `ThemeData.extensions` itself.
    final ThemeData withExtensions = contributed.isEmpty
        ? base
        : base.copyWith(
            extensions: base.extensions.values.followedBy(contributed),
          );

    return overrides(withExtensions);
  }
}
