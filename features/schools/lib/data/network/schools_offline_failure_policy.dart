import 'package:app_core/core/data/urls.dart';
import 'package:app_core/core/data/utils/db_constants.dart';
import 'package:dio/dio.dart';

bool schoolsSupportsOfflineFallback(RequestOptions options) {
  final offlineFlag = options.extra[DbConstants.isOfflineApi];
  if (offlineFlag == false) return false;

  // Queuing a failed write changes local data and can replay it later.
  if (options.method != 'GET' && offlineFlag != true) return false;

  final path = options.path;
  final segments = (path.endsWith('.json')
          ? path.substring(0, path.length - '.json'.length)
          : path)
      .split('/');
  if (segments.any((part) => part.isEmpty)) return false;

  return switch ((options.method, segments)) {
    ('GET' || 'PATCH', [Urls.schools]) => true,
    ('DELETE', [Urls.schools, _]) => true,
    ('PATCH', [Urls.schoolDetails]) => true,
    ('GET' || 'DELETE', [Urls.schoolDetails, _]) => true,
    ('GET' || 'PATCH' || 'DELETE', [Urls.students, _]) => true,
    ('GET' || 'DELETE', [Urls.students, _, _]) => true,
    _ => false,
  };
}
