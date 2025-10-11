import 'dart:convert';

import 'package:injectable/injectable.dart';

import '../constants/api_endpoints.dart';
import '../constants/app_constants.dart';
import '../network/dio_client.dart';
import '../storage/local_storage_service.dart';
import 'app_environment.dart';

/// Lightweight remote config adapter with environment + Laravel fallbacks.
@LazySingleton()
class FeatureFlagService {
  FeatureFlagService(this._dioClient, this._localStorage);

  final DioClient _dioClient;
  final LocalStorageService _localStorage;

  Map<String, dynamic> _flags = const {};
  bool _initialized = false;

  bool get isInitialized => _initialized;
  Map<String, dynamic> get allFlags => Map.unmodifiable(_flags);

  Future<void> load({bool forceRefresh = false}) async {
    final baseFlags = Map<String, dynamic>.from(AppEnvironment.current.featureFlags);
    _flags = {...baseFlags};

    if (!forceRefresh) {
      final cached = _localStorage.getCachedFeatureFlags();
      if (cached != null) {
        try {
          final decoded = jsonDecode(cached);
          if (decoded is Map<String, dynamic>) {
            _flags.addAll(decoded);
          } else if (decoded is Map) {
            _flags.addAll(decoded.map((key, value) => MapEntry(key.toString(), value)));
          }
        } catch (_) {
          // Ignore cache parsing errors and continue with env flags.
        }
      }
    }

    final shouldRefresh = forceRefresh ||
        !_localStorage.isCacheValid(
          AppConstants.featureFlagsCacheKey,
          AppConstants.mediumCacheDuration,
        );

    if (shouldRefresh) {
      try {
        final response = await _dioClient.get<Map<String, dynamic>>(
          ApiEndpoints.featureFlags,
        );
        final data = response.data;
        if (data != null && data.isNotEmpty) {
          _flags.addAll(data);
          await _localStorage.cacheFeatureFlags(jsonEncode(data));
        }
      } catch (_) {
        // Remote overrides are optional; the app should keep running with env/cache values.
      }
    }

    _initialized = true;
  }

  bool isEnabled(String key, {bool defaultValue = false}) {
    final value = _flags[key];
    if (value is bool) return value;
    if (value is num) return value != 0;
    if (value is String) {
      final normalized = value.toLowerCase();
      if (normalized == 'true') return true;
      if (normalized == 'false') return false;
    }
    return defaultValue;
  }

  T? getValue<T>(String key, {T? defaultValue}) {
    final value = _flags[key];
    if (value is T) {
      return value;
    }

    if (value is String && T == bool) {
      return (value.toLowerCase() == 'true') as T;
    }

    if (value is num && T == bool) {
      return (value != 0) as T;
    }

    return defaultValue;
  }

  Future<void> refresh() => load(forceRefresh: true);

  Future<void> clearCache() async {
    await _localStorage.clearCache(AppConstants.featureFlagsCacheKey);
    _initialized = false;
  }
}
