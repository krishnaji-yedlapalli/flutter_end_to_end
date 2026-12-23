import 'dart:io';
import 'package:firebase_crashlytics/firebase_crashlytics.dart';
import 'package:flutter/foundation.dart';

class ReportError {
  static Future<void> errorLog(Object error, [StackTrace? stackTrace]) async {
    if (kIsWeb || Platform.isLinux) {
      debugPrint('[non-fatal] $error');
      return;
    }
    try {
      await FirebaseCrashlytics.instance
          .recordError(error, stackTrace, fatal: false);
    } catch (_) {
      debugPrint('[non-fatal] $error');
    }
  }
}
