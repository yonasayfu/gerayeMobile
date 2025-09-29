import 'package:injectable/injectable.dart';

import '../../core/constants/api_endpoints.dart';
import '../../core/errors/exceptions.dart';
import '../../core/network/dio_client.dart';
import '../models/user_model.dart';

abstract class AuthRemoteDataSource {
  Future<AuthResponse> login(LoginRequest request);
  Future<AuthResponse> register(RegisterRequest request);
  Future<void> logout();
  Future<AuthResponse> refreshToken(String refreshToken);
  Future<void> forgotPassword(ForgotPasswordRequest request);
  Future<void> resetPassword(ResetPasswordRequest request);
  Future<UserModel> getCurrentUser();
  Future<void> updateProfile(Map<String, dynamic> data);
  Future<void> changePassword(String currentPassword, String newPassword);
}

@LazySingleton(as: AuthRemoteDataSource)
class AuthRemoteDataSourceImpl implements AuthRemoteDataSource {
  final DioClient _dioClient;

  AuthRemoteDataSourceImpl(this._dioClient);

  @override
  Future<AuthResponse> login(LoginRequest request) async {
    try {
      final response = await _dioClient.post(
        ApiEndpoints.login,
        data: request.toJson(),
      );
      return AuthResponse.fromJson(_expectMap(response.data));
    } catch (e) {
      if (e is AppException) rethrow;
      throw ServerException(message: e.toString());
    }
  }

  @override
  Future<AuthResponse> register(RegisterRequest request) async {
    try {
      final response = await _dioClient.post(
        ApiEndpoints.register,
        data: request.toJson(),
      );
      return AuthResponse.fromJson(_expectMap(response.data));
    } catch (e) {
      if (e is AppException) rethrow;
      throw ServerException(message: e.toString());
    }
  }

  @override
  Future<void> logout() async {
    try {
      await _dioClient.post(ApiEndpoints.logout);
    } catch (e) {
      if (e is AppException) rethrow;
      throw ServerException(message: e.toString());
    }
  }

  @override
  Future<AuthResponse> refreshToken(String refreshToken) async {
    throw AuthException(message: 'Token refresh is not available', code: 501);
  }

  @override
  Future<void> forgotPassword(ForgotPasswordRequest request) async {
    try {
      final response = await _dioClient.post(
        ApiEndpoints.forgotPassword,
        data: request.toJson(),
      );
      final data = _expectMap(response.data);
      if (response.statusCode != null && response.statusCode! >= 400) {
        throw ServerException(
          message: data['message']?.toString() ?? 'Failed to send reset email',
          code: response.statusCode,
        );
      }
    } catch (e) {
      if (e is AppException) rethrow;
      throw ServerException(message: e.toString());
    }
  }

  @override
  Future<void> resetPassword(ResetPasswordRequest request) async {
    try {
      final response = await _dioClient.post(
        ApiEndpoints.resetPassword,
        data: request.toJson(),
      );
      final data = _expectMap(response.data);
      if (response.statusCode != null && response.statusCode! >= 400) {
        throw ServerException(
          message: data['message']?.toString() ?? 'Password reset failed',
          code: response.statusCode,
        );
      }
    } catch (e) {
      if (e is AppException) rethrow;
      throw ServerException(message: e.toString());
    }
  }

  @override
  Future<UserModel> getCurrentUser() async {
    try {
      final response = await _dioClient.get(ApiEndpoints.user);
      final body = _expectMap(response.data);
      final data = body['data'] is Map<String, dynamic>
          ? Map<String, dynamic>.from(body['data'] as Map<String, dynamic>)
          : body;
      if (body['modules'] is Map<String, dynamic>) {
        data['modules'] = body['modules'];
      }
      return UserModel.fromJson(data);
    } catch (e) {
      if (e is AppException) rethrow;
      throw ServerException(message: e.toString());
    }
  }

  @override
  Future<void> updateProfile(Map<String, dynamic> data) async {
    try {
      final response = await _dioClient.patch(
        ApiEndpoints.user,
        data: data,
      );
      final body = _expectMap(response.data);
      if (response.statusCode != null && response.statusCode! >= 400) {
        throw ServerException(
          message: body['message']?.toString() ?? 'Profile update failed',
          code: response.statusCode,
        );
      }
    } catch (e) {
      if (e is AppException) rethrow;
      throw ServerException(message: e.toString());
    }
  }

  @override
  Future<void> changePassword(String currentPassword, String newPassword) async {
    try {
      throw ServerException(message: 'Password change endpoint is not available');
    } catch (e) {
      if (e is AppException) rethrow;
      throw ServerException(message: e.toString());
    }
  }

  Map<String, dynamic> _expectMap(dynamic raw) {
    if (raw is Map<String, dynamic>) {
      return raw;
    }
    throw ServerException(message: 'Unexpected response format from server');
  }
}
