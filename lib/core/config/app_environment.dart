import 'dart:convert';

import 'package:flutter/services.dart' show rootBundle;

/// Runtime environment loader for the mobile app.
///
/// Reads JSON config files under `assets/config/` based on the `APP_ENV`
/// dart-define (defaults to development). Call [load] during app startup
/// before any network clients or constants are accessed.
class AppEnvironment {
  const AppEnvironment({
    required this.name,
    required this.baseUrl,
    required this.apiVersion,
    this.enableAnalytics = false,
    this.featureFlags = const <String, dynamic>{},
  });

  final String name;
  final String baseUrl;
  final String apiVersion;
  final bool enableAnalytics;
  final Map<String, dynamic> featureFlags;

  static AppEnvironment? _current;
  static const String _defaultEnv = 'development';

  static AppEnvironment get current {
    final instance = _current;
    if (instance == null) {
      throw StateError('AppEnvironment.load() must be called before use.');
    }
    return instance;
  }

  static Future<void> load({String? overrideName}) async {
    if (_current != null) return;
    final envName = overrideName ?? const String.fromEnvironment('APP_ENV', defaultValue: _defaultEnv);
    final fileName = 'assets/config/env.$envName.json';
    final raw = await rootBundle.loadString(fileName);
    final Map<String, dynamic> json = jsonDecode(raw) as Map<String, dynamic>;
    final flagsRaw = json['featureFlags'];
    final featureFlags = flagsRaw is Map<String, dynamic>
        ? Map<String, dynamic>.from(flagsRaw)
        : <String, dynamic>{};

    _current = AppEnvironment(
      name: envName,
      baseUrl: (json['baseUrl'] as String).trim(),
      apiVersion: (json['apiVersion'] as String?)?.trim() ?? 'v1',
      enableAnalytics: json['enableAnalytics'] == true,
      featureFlags: featureFlags,
    );
  }
}
