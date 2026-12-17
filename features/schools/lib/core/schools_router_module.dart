import 'package:app_core/core/routing/routing_exports.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:schools/core/school_module_wrapper_page.dart';
import 'package:schools/presentation/pages/schools/schools_page.dart';
import 'package:schools/shared/models/school_view_model.dart';
import 'package:ui_kit/mixins/mixins.dart';

import '../presentation/screens/school_details/school_details.dart';
import '../presentation/screens/student/student.dart';

class SchoolRouterModule implements FeatureRouteModule {
  const SchoolRouterModule();

  static const _segment = 'schools';

  @override
  String entryLocation(String parentPath) => '$parentPath/$_segment';

  static bool _validId(String id) =>
      id.trim() == id && !RegExp(r'[\x00-\x1f\x7f]').hasMatch(id);

  static final _schoolShellNavigatorKey = GlobalKey<NavigatorState>();

  static get schoolShellNavigatorKey => _schoolShellNavigatorKey;

  @override
  ShellRoute buildRoute(String parentPath) {
    String? validate(GoRouterState state, List<String> keys) {
      for (final key in keys) {
        if (RouterHelper.validateQuery(state.uri, key, accepts: _validId) !=
            null) {
          return entryLocation(parentPath);
        }
      }
      return null;
    }

    return ShellRoute(
      navigatorKey: _schoolShellNavigatorKey,
      builder: (context, state, child) {
        return SchoolModuleWrapperPage(child: child);
      },
      routes: [
        GoRoute(
          path: _segment,
          name: 'schools',
          parentNavigatorKey: _schoolShellNavigatorKey,
          pageBuilder: (BuildContext context, GoRouterState state) {
            return const NoTransitionPage(child: SchoolsPage());
          },
          onExit: (context, state) async {
            bool res = await CustomDialogs.buildAlertDialogWithYesOrNo(
              context,
              title: '!!! Alert !!!',
              content: 'Are you sure you want to exit?',
            );
            return res;
          },
          routes: [
            GoRoute(
              path: 'school-details',
              name: 'schoolDetails',
              parentNavigatorKey: _schoolShellNavigatorKey,
              redirect: (BuildContext context, GoRouterState state) =>
                  validate(state, ['schoolId']),
              pageBuilder: (BuildContext context, GoRouterState state) {
                return NoTransitionPage(
                  child: SchoolDetails(
                    state.uri.queryParameters['schoolId'] ?? '',
                    state.extra != null && state.extra is SchoolViewModel
                        ? state.extra as SchoolViewModel
                        : null,
                  ),
                );
              },
              routes: [
                GoRoute(
                  parentNavigatorKey: _schoolShellNavigatorKey,
                  path: 'student',
                  name: 'student',
                  redirect: (BuildContext context, GoRouterState state) =>
                      validate(state, ['schoolId', 'studentId']),
                  builder: (context, state) {
                    return Student(
                      studentId: state.uri.queryParameters['studentId'] ?? '',
                      schoolId: state.uri.queryParameters['schoolId'] ?? '',
                    );
                  },
                ),
              ],
            ),
          ],
        ),
      ],
    );
  }
}
