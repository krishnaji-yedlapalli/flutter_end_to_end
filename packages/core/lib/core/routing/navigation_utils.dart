import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

/// Home replaces the route location. Back remains a normal navigator pop.
abstract final class NavigationUtils {
  static String? _home;

  /// Called by the host before mounting its router.
  static void configureHome(String location) => _home = location;

  /// Requests the host destination through GoRouter, respecting exit guards.
  static bool navigateToHome(BuildContext context) {
    final home = _home;
    if (home == null) return false;
    GoRouter.of(context).go(home);
    return true;
  }
}
