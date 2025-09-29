import 'package:dartz/dartz.dart';
import 'package:injectable/injectable.dart';

import '../../core/errors/failures.dart';
import '../../domain/entities/app_settings.dart';
import '../../domain/repositories/settings_repository.dart';
import '../datasources/settings_local_datasource.dart';
import '../datasources/settings_remote_datasource.dart';

@LazySingleton(as: SettingsRepository)
class SettingsRepositoryImpl implements SettingsRepository {
  final SettingsLocalDataSource _localDataSource;
  final SettingsRemoteDataSource _remoteDataSource;

  SettingsRepositoryImpl(
    this._localDataSource,
    this._remoteDataSource,
  );

  @override
  Future<Either<Failure, AppSettings>> getSettings() async {
    try {
      final localSettings = await _localDataSource.getSettings();

      try {
        final remote = await _remoteDataSource.fetchNotificationSettings();
        final push = remote['enable_push'];
        final email = remote['enable_email'];
        final merged = localSettings.copyWith(
          isNotificationsEnabled: remote['enable_notifications'] is bool
              ? remote['enable_notifications'] as bool
              : (push is bool && email is bool ? (push || email) : localSettings.isNotificationsEnabled),
          isPushNotificationsEnabled: push is bool ? push : localSettings.isPushNotificationsEnabled,
          isEmailNotificationsEnabled: email is bool ? email : localSettings.isEmailNotificationsEnabled,
        );
        await _localDataSource.saveSettings(merged);
        return Right(merged);
      } catch (e) {
        // Fallback to local settings if remote fails
        return Right(localSettings);
      }
    } catch (e) {
      return Left(UnknownFailure(message: e.toString()));
    }
  }

  @override
  Future<Either<Failure, void>> saveSettings(AppSettings settings) async {
    try {
      await _localDataSource.saveSettings(settings);
      return const Right(null);
    } catch (e) {
      return Left(UnknownFailure(message: e.toString()));
    }
  }

  @override
  Future<Either<Failure, void>> updateThemeMode(AppThemeMode themeMode) async {
    try {
      final currentSettings = await _localDataSource.getSettings();
      final updatedSettings = currentSettings.copyWith(themeMode: themeMode);
      await _localDataSource.saveSettings(updatedSettings);
      return const Right(null);
    } catch (e) {
      return Left(UnknownFailure(message: e.toString()));
    }
  }

  @override
  Future<Either<Failure, void>> updateLanguage(AppLanguage language) async {
    try {
      final currentSettings = await _localDataSource.getSettings();
      final updatedSettings = currentSettings.copyWith(language: language);
      await _localDataSource.saveSettings(updatedSettings);
      return const Right(null);
    } catch (e) {
      return Left(UnknownFailure(message: e.toString()));
    }
  }

  @override
  Future<Either<Failure, void>> updateFontSize(FontSize fontSize) async {
    try {
      final currentSettings = await _localDataSource.getSettings();
      final updatedSettings = currentSettings.copyWith(fontSize: fontSize);
      await _localDataSource.saveSettings(updatedSettings);
      return const Right(null);
    } catch (e) {
      return Left(UnknownFailure(message: e.toString()));
    }
  }

  @override
  Future<Either<Failure, void>> updateNotificationSettings({
    bool? isNotificationsEnabled,
    bool? isPushNotificationsEnabled,
    bool? isEmailNotificationsEnabled,
    NotificationFrequency? frequency,
  }) async {
    try {
      final currentSettings = await _localDataSource.getSettings();
      final updatedSettings = currentSettings.copyWith(
        isNotificationsEnabled: isNotificationsEnabled,
        isPushNotificationsEnabled: isPushNotificationsEnabled,
        isEmailNotificationsEnabled: isEmailNotificationsEnabled,
        notificationFrequency: frequency,
      );
      await _localDataSource.saveSettings(updatedSettings);

      try {
        final payload = <String, dynamic>{
          if (isPushNotificationsEnabled != null) 'enable_push': isPushNotificationsEnabled,
          if (isEmailNotificationsEnabled != null) 'enable_email': isEmailNotificationsEnabled,
          if (isNotificationsEnabled != null) 'enable_notifications': isNotificationsEnabled,
        };
        if (payload.isNotEmpty) {
          await _remoteDataSource.updateNotificationSettings(payload);
        }
      } catch (_) {
        // ignore remote failure to keep UI responsive
      }
      return const Right(null);
    } catch (e) {
      return Left(UnknownFailure(message: e.toString()));
    }
  }

  @override
  Future<Either<Failure, void>> updateSecuritySettings({
    bool? isBiometricEnabled,
    bool? isAutoLockEnabled,
    int? autoLockDuration,
  }) async {
    try {
      final currentSettings = await _localDataSource.getSettings();
      final updatedSettings = currentSettings.copyWith(
        isBiometricEnabled: isBiometricEnabled,
        isAutoLockEnabled: isAutoLockEnabled,
        autoLockDuration: autoLockDuration,
      );
      await _localDataSource.saveSettings(updatedSettings);
      return const Right(null);
    } catch (e) {
      return Left(UnknownFailure(message: e.toString()));
    }
  }

  @override
  Future<Either<Failure, void>> updatePrivacySettings({
    bool? isLocationEnabled,
    bool? isAnalyticsEnabled,
    bool? isCrashReportingEnabled,
  }) async {
    try {
      final currentSettings = await _localDataSource.getSettings();
      final updatedSettings = currentSettings.copyWith(
        isLocationEnabled: isLocationEnabled,
        isAnalyticsEnabled: isAnalyticsEnabled,
        isCrashReportingEnabled: isCrashReportingEnabled,
      );
      await _localDataSource.saveSettings(updatedSettings);
      return const Right(null);
    } catch (e) {
      return Left(UnknownFailure(message: e.toString()));
    }
  }

  @override
  Future<Either<Failure, void>> updateDataSettings({
    bool? isDataSaverEnabled,
    bool? isAutoDownloadEnabled,
  }) async {
    try {
      final currentSettings = await _localDataSource.getSettings();
      final updatedSettings = currentSettings.copyWith(
        isDataSaverEnabled: isDataSaverEnabled,
        isAutoDownloadEnabled: isAutoDownloadEnabled,
      );
      await _localDataSource.saveSettings(updatedSettings);
      return const Right(null);
    } catch (e) {
      return Left(UnknownFailure(message: e.toString()));
    }
  }

  @override
  Future<Either<Failure, void>> resetSettings() async {
    try {
      await _localDataSource.resetSettings();
      return const Right(null);
    } catch (e) {
      return Left(UnknownFailure(message: e.toString()));
    }
  }

  @override
  Future<Either<Failure, void>> exportSettings() async {
    try {
      await _localDataSource.exportSettings();
      return const Right(null);
    } catch (e) {
      return Left(UnknownFailure(message: e.toString()));
    }
  }

  @override
  Future<Either<Failure, void>> importSettings(String settingsJson) async {
    try {
      await _localDataSource.importSettings(settingsJson);
      return const Right(null);
    } catch (e) {
      return Left(UnknownFailure(message: e.toString()));
    }
  }
}
