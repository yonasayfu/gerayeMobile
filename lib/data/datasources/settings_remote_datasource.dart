import 'package:injectable/injectable.dart';
import '../../core/constants/api_endpoints.dart';
import '../../core/errors/exceptions.dart';
import '../../core/network/dio_client.dart';

abstract class SettingsRemoteDataSource {
  Future<Map<String, dynamic>> fetchNotificationSettings();
  Future<void> updateNotificationSettings(Map<String, dynamic> payload);
}

@LazySingleton(as: SettingsRemoteDataSource)
class SettingsRemoteDataSourceImpl implements SettingsRemoteDataSource {
  final DioClient _dioClient;

  SettingsRemoteDataSourceImpl(this._dioClient);

  @override
  Future<Map<String, dynamic>> fetchNotificationSettings() async {
    try {
      final response = await _dioClient.get(ApiEndpoints.notificationPreferences);
      if (response.statusCode != null && response.statusCode! >= 400) {
        throw ServerException(message: 'Failed to fetch notification settings', code: response.statusCode);
      }

      if (response.data is Map<String, dynamic>) {
        final data = response.data as Map<String, dynamic>;
        if (data['data'] is Map<String, dynamic>) {
          return Map<String, dynamic>.from(data['data'] as Map);
        }
        return data;
      }

      return {};
    } catch (e) {
      if (e is AppException) rethrow;
      throw ServerException(message: e.toString());
    }
  }

  @override
  Future<void> updateNotificationSettings(Map<String, dynamic> payload) async {
    try {
      final response = await _dioClient.put(
        ApiEndpoints.notificationPreferences,
        data: payload,
      );

      if (response.statusCode != null && response.statusCode! >= 400) {
        throw ServerException(message: 'Failed to update notification settings', code: response.statusCode);
      }
    } catch (e) {
      if (e is AppException) rethrow;
      throw ServerException(message: e.toString());
    }
  }
}
