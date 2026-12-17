import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

/// Why a required query value was rejected.
enum QueryProblem { missing, blank, malformed }

/// Shared URL validation. The owning feature selects the recovery destination.
abstract final class RouterHelper {
  /// Rejects ambiguous repeated keys. A feature may supply a stricter format.
  static QueryProblem? validateQuery(
    Uri uri,
    String key, {
    bool Function(String)? accepts,
  }) {
    final values = uri.queryParametersAll[key];
    if (values == null) return QueryProblem.missing;
    if (values.length != 1) return QueryProblem.malformed;
    final value = values.single;
    if (value.trim().isEmpty) return QueryProblem.blank;
    if (accepts != null && !accepts(value)) return QueryProblem.malformed;
    return null;
  }
}
