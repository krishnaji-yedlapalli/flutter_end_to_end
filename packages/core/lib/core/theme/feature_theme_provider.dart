import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

import 'feature_theme_module.dart';

/// Publishes per-feature theme contributions to the widget tree.
///
/// `app_core` cannot import feature packages, so the host owns the concrete
/// map — the same arrangement as `Routing.featureRoutes` for routing.
///
/// Mount this below `MaterialApp` (its `builder:` is the natural spot) so it
/// sits above all route content and below the app theme.
class FeatureThemeProvider extends InheritedWidget {
  const FeatureThemeProvider({
    super.key,
    required this.modules,
    required super.child,
  });

  final Map<String, FeatureThemeModule> modules;

  /// The module registered under [featureKey], or null when no provider is
  /// mounted or nothing is registered under that key.
  static FeatureThemeModule? moduleOf(
    BuildContext context,
    String featureKey,
  ) =>
      context
          .dependOnInheritedWidgetOfExactType<FeatureThemeProvider>()
          ?.modules[featureKey];

  @override
  bool updateShouldNotify(FeatureThemeProvider oldWidget) =>
      !mapEquals(modules, oldWidget.modules);
}
