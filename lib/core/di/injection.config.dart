// GENERATED CODE - DO NOT MODIFY BY HAND

// **************************************************************************
// InjectableConfigGenerator
// **************************************************************************

// ignore_for_file: type=lint
// coverage:ignore-file

// ignore_for_file: no_leading_underscores_for_library_prefixes
import 'package:connectivity_plus/connectivity_plus.dart' as _i895;
import 'package:dio/dio.dart' as _i361;
import 'package:flutter_secure_storage/flutter_secure_storage.dart' as _i558;
import 'package:geraye_healthcare_mobile/core/analytics/analytics_service.dart'
    as _i665;
import 'package:geraye_healthcare_mobile/core/config/feature_flag_service.dart' as _i112;
import 'package:geraye_healthcare_mobile/core/database/database_service.dart'
    as _i610;
import 'package:geraye_healthcare_mobile/core/di/injection.dart' as _i73;
import 'package:geraye_healthcare_mobile/core/network/dio_client.dart' as _i562;
import 'package:geraye_healthcare_mobile/core/network/network_info.dart'
    as _i542;
import 'package:geraye_healthcare_mobile/core/notifications/notification_service.dart'
    as _i279;
import 'package:geraye_healthcare_mobile/core/storage/local_storage_service.dart'
    as _i365;
import 'package:geraye_healthcare_mobile/core/storage/secure_storage_service.dart'
    as _i824;
import 'package:geraye_healthcare_mobile/core/sync/background_sync_service.dart'
    as _i540;
import 'package:geraye_healthcare_mobile/core/sync/conflict_resolution_service.dart'
    as _i1053;
import 'package:geraye_healthcare_mobile/core/sync/sync_service.dart' as _i359;
import 'package:geraye_healthcare_mobile/data/datasources/auth_remote_datasource.dart'
    as _i83;
import 'package:geraye_healthcare_mobile/data/datasources/healthcare_api_service.dart'
    as _i62;
import 'package:geraye_healthcare_mobile/data/datasources/message_local_datasource.dart'
    as _i197;
import 'package:geraye_healthcare_mobile/data/datasources/message_remote_datasource.dart'
    as _i1006;
import 'package:geraye_healthcare_mobile/data/datasources/patient_remote_datasource.dart'
    as _i715;
import 'package:geraye_healthcare_mobile/data/datasources/settings_local_datasource.dart'
    as _i331;
import 'package:geraye_healthcare_mobile/data/datasources/settings_remote_datasource.dart'
    as _i23;
import 'package:geraye_healthcare_mobile/data/datasources/user_local_datasource.dart'
    as _i701;
import 'package:geraye_healthcare_mobile/data/datasources/user_remote_datasource.dart'
    as _i1066;
import 'package:geraye_healthcare_mobile/data/repositories/auth_repository_impl.dart'
    as _i683;
import 'package:geraye_healthcare_mobile/data/repositories/healthcare_repository.dart'
    as _i408;
import 'package:geraye_healthcare_mobile/data/repositories/message_repository_impl.dart'
    as _i771;
import 'package:geraye_healthcare_mobile/data/repositories/patient_repository_impl.dart'
    as _i383;
import 'package:geraye_healthcare_mobile/data/repositories/settings_repository_impl.dart'
    as _i304;
import 'package:geraye_healthcare_mobile/data/repositories/user_repository_impl.dart'
    as _i991;
import 'package:geraye_healthcare_mobile/domain/repositories/auth_repository.dart'
    as _i995;
import 'package:geraye_healthcare_mobile/domain/repositories/message_repository.dart'
    as _i972;
import 'package:geraye_healthcare_mobile/domain/repositories/patient_repository.dart'
    as _i600;
import 'package:geraye_healthcare_mobile/domain/repositories/settings_repository.dart'
    as _i644;
import 'package:geraye_healthcare_mobile/domain/repositories/user_repository.dart'
    as _i1036;
import 'package:geraye_healthcare_mobile/domain/usecases/auth_usecases.dart'
    as _i58;
import 'package:geraye_healthcare_mobile/domain/usecases/settings_usecases.dart'
    as _i686;
import 'package:geraye_healthcare_mobile/domain/usecases/user_usecases.dart'
    as _i1058;
import 'package:get_it/get_it.dart' as _i174;
import 'package:injectable/injectable.dart' as _i526;
import 'package:shared_preferences/shared_preferences.dart' as _i460;

extension GetItInjectableX on _i174.GetIt {
// initializes the registration of main-scope dependencies inside of GetIt
  Future<_i174.GetIt> init({
    String? environment,
    _i526.EnvironmentFilter? environmentFilter,
  }) async {
    final gh = _i526.GetItHelper(
      this,
      environment,
      environmentFilter,
    );
    final registerModule = _$RegisterModule();
    await gh.factoryAsync<_i460.SharedPreferences>(
      () => registerModule.prefs,
      preResolve: true,
    );
    gh.singleton<_i610.DatabaseService>(() => _i610.DatabaseService());
    gh.singleton<_i1053.ConflictResolutionService>(
        () => _i1053.ConflictResolutionService());
    gh.lazySingleton<_i558.FlutterSecureStorage>(
        () => registerModule.secureStorage);
    gh.lazySingleton<_i361.Dio>(() => registerModule.dio);
    gh.lazySingleton<_i895.Connectivity>(() => registerModule.connectivity);
    gh.lazySingleton<_i665.AnalyticsService>(
        () => registerModule.analyticsService);
    gh.lazySingleton<_i112.FeatureFlagService>(
        () => _i112.FeatureFlagService(
              gh<_i562.DioClient>(),
              gh<_i365.LocalStorageService>(),
            ));
    gh.lazySingleton<_i365.LocalStorageService>(() =>
        registerModule.localStorageService(gh<_i460.SharedPreferences>()));
    gh.lazySingleton<_i542.NetworkInfo>(
        () => _i542.NetworkInfoImpl(gh<_i895.Connectivity>()));
    gh.lazySingleton<_i62.HealthcareApiService>(
        () => registerModule.healthcareApiService(gh<_i361.Dio>()));
    gh.lazySingleton<_i197.MessageLocalDataSource>(
        () => _i197.MessageLocalDataSourceImpl(
              gh<_i610.DatabaseService>(),
              gh<_i365.LocalStorageService>(),
            ));
    gh.lazySingleton<_i824.SecureStorageService>(() =>
        registerModule.secureStorageService(gh<_i558.FlutterSecureStorage>()));
    gh.singleton<_i540.DataIntegrityService>(
        () => _i540.DataIntegrityService(gh<_i610.DatabaseService>()));
    gh.singleton<_i540.ConnectivityService>(
        () => _i540.ConnectivityService(gh<_i895.Connectivity>()));
    gh.singleton<_i279.NotificationService>(() =>
        _i279.NotificationService.create(gh<_i365.LocalStorageService>()));
    gh.lazySingleton<_i562.DioClient>(() => registerModule.dioClient(
          gh<_i361.Dio>(),
          gh<_i824.SecureStorageService>(),
        ));
    gh.lazySingleton<_i331.SettingsLocalDataSource>(
        () => _i331.SettingsLocalDataSourceImpl(
              gh<_i365.LocalStorageService>(),
              gh<_i824.SecureStorageService>(),
            ));
    gh.lazySingleton<_i715.PatientRemoteDataSource>(
        () => _i715.PatientRemoteDataSourceImpl(gh<_i562.DioClient>()));
    gh.lazySingleton<_i83.AuthRemoteDataSource>(
        () => _i83.AuthRemoteDataSourceImpl(gh<_i562.DioClient>()));
    gh.lazySingleton<_i23.SettingsRemoteDataSource>(
        () => _i23.SettingsRemoteDataSourceImpl(gh<_i562.DioClient>()));
    gh.lazySingleton<_i1006.MessageRemoteDataSource>(
        () => _i1006.MessageRemoteDataSourceImpl(gh<_i562.DioClient>()));
    gh.lazySingleton<_i1066.UserRemoteDataSource>(
        () => _i1066.UserRemoteDataSourceImpl(gh<_i562.DioClient>()));
    gh.singleton<_i359.SyncService>(() => _i359.SyncService(
          gh<_i610.DatabaseService>(),
          gh<_i562.DioClient>(),
          gh<_i365.LocalStorageService>(),
          gh<_i895.Connectivity>(),
          gh<_i1053.ConflictResolutionService>(),
        ));
    gh.singleton<_i540.BackgroundSyncService>(() => _i540.BackgroundSyncService(
          gh<_i359.SyncService>(),
          gh<_i895.Connectivity>(),
          gh<_i365.LocalStorageService>(),
          gh<_i824.SecureStorageService>(),
        ));
    gh.lazySingleton<_i701.UserLocalDataSource>(
        () => _i701.UserLocalDataSourceImpl(
              gh<_i610.DatabaseService>(),
              gh<_i359.SyncService>(),
            ));
    gh.singleton<_i540.OfflineQueueManager>(() => _i540.OfflineQueueManager(
          gh<_i359.SyncService>(),
          gh<_i540.ConnectivityService>(),
          gh<_i540.BackgroundSyncService>(),
        ));
    gh.lazySingleton<_i995.AuthRepository>(() => _i683.AuthRepositoryImpl(
          gh<_i83.AuthRemoteDataSource>(),
          gh<_i824.SecureStorageService>(),
        ));
    gh.lazySingleton<_i644.SettingsRepository>(
        () => _i304.SettingsRepositoryImpl(
              gh<_i331.SettingsLocalDataSource>(),
              gh<_i23.SettingsRemoteDataSource>(),
            ));
    gh.factory<_i686.GetSettingsUseCase>(
        () => _i686.GetSettingsUseCase(gh<_i644.SettingsRepository>()));
    gh.factory<_i686.SaveSettingsUseCase>(
        () => _i686.SaveSettingsUseCase(gh<_i644.SettingsRepository>()));
    gh.factory<_i686.UpdateThemeModeUseCase>(
        () => _i686.UpdateThemeModeUseCase(gh<_i644.SettingsRepository>()));
    gh.factory<_i686.UpdateLanguageUseCase>(
        () => _i686.UpdateLanguageUseCase(gh<_i644.SettingsRepository>()));
    gh.factory<_i686.UpdateFontSizeUseCase>(
        () => _i686.UpdateFontSizeUseCase(gh<_i644.SettingsRepository>()));
    gh.factory<_i686.UpdateNotificationSettingsUseCase>(() =>
        _i686.UpdateNotificationSettingsUseCase(
            gh<_i644.SettingsRepository>()));
    gh.factory<_i686.UpdateSecuritySettingsUseCase>(() =>
        _i686.UpdateSecuritySettingsUseCase(gh<_i644.SettingsRepository>()));
    gh.factory<_i686.UpdatePrivacySettingsUseCase>(() =>
        _i686.UpdatePrivacySettingsUseCase(gh<_i644.SettingsRepository>()));
    gh.factory<_i686.UpdateDataSettingsUseCase>(
        () => _i686.UpdateDataSettingsUseCase(gh<_i644.SettingsRepository>()));
    gh.factory<_i686.ResetSettingsUseCase>(
        () => _i686.ResetSettingsUseCase(gh<_i644.SettingsRepository>()));
    gh.factory<_i686.ExportSettingsUseCase>(
        () => _i686.ExportSettingsUseCase(gh<_i644.SettingsRepository>()));
    gh.factory<_i686.ImportSettingsUseCase>(
        () => _i686.ImportSettingsUseCase(gh<_i644.SettingsRepository>()));
    gh.lazySingleton<_i600.PatientRepository>(() => _i383.PatientRepositoryImpl(
          gh<_i715.PatientRemoteDataSource>(),
          gh<_i542.NetworkInfo>(),
          gh<_i540.OfflineQueueManager>(),
        ));
    gh.lazySingleton<_i408.HealthcareRepository>(
        () => _i408.HealthcareRepositoryImpl(
              gh<_i62.HealthcareApiService>(),
              gh<_i542.NetworkInfo>(),
              gh<_i540.OfflineQueueManager>(),
              gh<_i365.LocalStorageService>(),
            ));
    gh.lazySingleton<_i1036.UserRepository>(() => _i991.UserRepositoryImpl(
          gh<_i1066.UserRemoteDataSource>(),
          gh<_i701.UserLocalDataSource>(),
          gh<_i540.ConnectivityService>(),
          gh<_i540.OfflineQueueManager>(),
        ));
    gh.factory<_i58.LoginUseCase>(
        () => _i58.LoginUseCase(gh<_i995.AuthRepository>()));
    gh.factory<_i58.RegisterUseCase>(
        () => _i58.RegisterUseCase(gh<_i995.AuthRepository>()));
    gh.factory<_i58.LogoutUseCase>(
        () => _i58.LogoutUseCase(gh<_i995.AuthRepository>()));
    gh.factory<_i58.GetCurrentUserUseCase>(
        () => _i58.GetCurrentUserUseCase(gh<_i995.AuthRepository>()));
    gh.factory<_i58.ForgotPasswordUseCase>(
        () => _i58.ForgotPasswordUseCase(gh<_i995.AuthRepository>()));
    gh.factory<_i58.ResetPasswordUseCase>(
        () => _i58.ResetPasswordUseCase(gh<_i995.AuthRepository>()));
    gh.factory<_i58.UpdateProfileUseCase>(
        () => _i58.UpdateProfileUseCase(gh<_i995.AuthRepository>()));
    gh.factory<_i58.ChangePasswordUseCase>(
        () => _i58.ChangePasswordUseCase(gh<_i995.AuthRepository>()));
    gh.factory<_i58.CheckAuthStatusUseCase>(
        () => _i58.CheckAuthStatusUseCase(gh<_i995.AuthRepository>()));
    gh.factory<_i58.RefreshTokenUseCase>(
        () => _i58.RefreshTokenUseCase(gh<_i995.AuthRepository>()));
    gh.lazySingleton<_i972.MessageRepository>(() => _i771.MessageRepositoryImpl(
          gh<_i1006.MessageRemoteDataSource>(),
          gh<_i197.MessageLocalDataSource>(),
          gh<_i540.ConnectivityService>(),
          gh<_i540.OfflineQueueManager>(),
          gh<_i824.SecureStorageService>(),
        ));
    gh.factory<_i1058.GetUsersUseCase>(
        () => _i1058.GetUsersUseCase(gh<_i1036.UserRepository>()));
    gh.factory<_i1058.GetUserByIdUseCase>(
        () => _i1058.GetUserByIdUseCase(gh<_i1036.UserRepository>()));
    gh.factory<_i1058.UpdateUserUseCase>(
        () => _i1058.UpdateUserUseCase(gh<_i1036.UserRepository>()));
    gh.factory<_i1058.DeleteUserUseCase>(
        () => _i1058.DeleteUserUseCase(gh<_i1036.UserRepository>()));
    gh.factory<_i1058.SearchUsersUseCase>(
        () => _i1058.SearchUsersUseCase(gh<_i1036.UserRepository>()));
    gh.factory<_i1058.GetStaffUsersUseCase>(
        () => _i1058.GetStaffUsersUseCase(gh<_i1036.UserRepository>()));
    gh.factory<_i1058.UpdateUserRoleUseCase>(
        () => _i1058.UpdateUserRoleUseCase(gh<_i1036.UserRepository>()));
    gh.factory<_i1058.UpdateUserStatusUseCase>(
        () => _i1058.UpdateUserStatusUseCase(gh<_i1036.UserRepository>()));
    return this;
  }
}

class _$RegisterModule extends _i73.RegisterModule {}
