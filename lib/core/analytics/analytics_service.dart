import 'dart:async';

import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_crashlytics/firebase_crashlytics.dart';
import 'package:flutter/foundation.dart';

import '../constants/app_constants.dart';

/// Thin wrapper around analytics/crash reporting so we can toggle per env/brand.
class AnalyticsService {
  bool get _analyticsEnabled => AppConstants.analyticsEnabled;
  bool get _crashlyticsCollectionEnabled =>
      AppConstants.enableCrashReporting && _analyticsEnabled;

  FirebaseCrashlytics? get _crashlytics {
    if (!AppConstants.enableCrashReporting) return null;
    if (Firebase.apps.isEmpty) return null;
    return FirebaseCrashlytics.instance;
  }

  Future<void> initialize() async {
    final crashlytics = _crashlytics;
    if (crashlytics == null) {
      return;
    }

    try {
      await crashlytics.setCrashlyticsCollectionEnabled(
        _crashlyticsCollectionEnabled,
      );
    } catch (_) {
      // Swallow configuration issues; Crashlytics is optional in lower envs.
    }
  }

  void recordFlutterError(FlutterErrorDetails details) {
    final crashlytics = _crashlytics;
    if (crashlytics != null && _crashlyticsCollectionEnabled) {
      unawaited(crashlytics.recordFlutterError(details));
    }

    if (_analyticsEnabled) {
      _debugPrint('[Analytics] flutter_error', {
        'exception': details.exceptionAsString(),
        if (details.library != null) 'library': details.library,
      });
    }
  }

  void logEvent(String name, {Map<String, dynamic>? params}) {
    if (_analyticsEnabled) {
      _debugPrint('[Analytics] $name', params);
    }

    final crashlytics = _crashlytics;
    if (crashlytics != null && _crashlyticsCollectionEnabled) {
      final payload = params == null || params.isEmpty
          ? name
          : '$name ${params.toString()}';
      unawaited(crashlytics.log(payload));
    }
  }

  void logScreenView(String screenName) {
    logEvent('screen_view', params: {'screen_name': screenName});
  }

  void logError(
    Object error, {
    StackTrace? stackTrace,
    Map<String, dynamic>? context,
    bool fatal = false,
  }) {
    if (_analyticsEnabled) {
      _debugPrint('[Analytics] error', {
        'error': error.toString(),
        if (stackTrace != null) 'stack': stackTrace.toString(),
        if (context != null) ...context,
      });
    }

    final crashlytics = _crashlytics;
    if (crashlytics != null && _crashlyticsCollectionEnabled) {
      final info = context == null
          ? const <String>[]
          : context.entries
              .where((entry) => entry.key != 'reason')
              .map((entry) => '${entry.key}: ${entry.value}')
              .toList();
      unawaited(
        crashlytics.recordError(
          error,
          stackTrace ?? StackTrace.current,
          fatal: fatal,
          reason: context?['reason']?.toString(),
          information: info.isEmpty ? null : info.cast<Object>(),
        ),
      );
    }
  }

  void setUserId(String? userId) {
    if (_analyticsEnabled) {
      _debugPrint('[Analytics] set_user_id', {'user_id': userId});
    }

    final crashlytics = _crashlytics;
    if (crashlytics != null && _crashlyticsCollectionEnabled) {
      unawaited(crashlytics.setUserIdentifier(userId ?? 'anonymous'));
    }
  }

  void setUserProperties(Map<String, Object?> properties) {
    if (_analyticsEnabled) {
      _debugPrint('[Analytics] set_user_properties', properties);
    }

    final crashlytics = _crashlytics;
    if (crashlytics != null && _crashlyticsCollectionEnabled) {
      for (final entry in properties.entries) {
        final value = entry.value;
        if (value == null) continue;
        unawaited(crashlytics.setCustomKey(entry.key, value));
      }
    }
  }

  void clearUser() {
    setUserId(null);
  }

  void _debugPrint(String message, Map<String, dynamic>? params) {
    if (!kDebugMode) return;
    if (params == null || params.isEmpty) {
      // ignore: avoid_print
      print(message);
    } else {
      // ignore: avoid_print
      print('$message ${params.toString()}');
    }
  }
}
