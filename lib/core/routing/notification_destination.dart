import 'package:go_router/go_router.dart';

/// Accept only local destinations registered in this build of the host.
String notificationDestination(GoRouter router, String? path, String home) {
  if (path == null || !path.startsWith('/') || path.startsWith('//')) {
    return home;
  }
  try {
    final uri = Uri.parse(path);
    if (uri.hasScheme ||
        uri.hasAuthority ||
        router.configuration.findMatch(uri).isError) {
      return home;
    }
    // Decode now so malformed query bytes cannot reach a feature redirect.
    uri.queryParametersAll;
    return uri.toString();
  } on FormatException {
    return home;
  }
}
