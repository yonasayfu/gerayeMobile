import 'package:dio/dio.dart';
import 'package:injectable/injectable.dart';

import '../../core/constants/api_endpoints.dart';
import '../../core/errors/exceptions.dart';
import '../../core/network/dio_client.dart';
import '../models/user_model.dart';

abstract class UserRemoteDataSource {
  Future<List<UserModel>> getUsers({
    int page = 1,
    int limit = 20,
    String? search,
    String? role,
    String? department,
  });
  Future<UserModel> getUserById(int id);
  Future<UserModel> updateUser(int id, Map<String, dynamic> data);
  Future<void> deleteUser(int id);
  Future<List<UserModel>> searchUsers(String query);
  Future<List<UserModel>> getStaffUsers();
  Future<UserModel> updateUserRole(int id, String role);
  Future<UserModel> updateUserStatus(int id, bool isActive);
}

@LazySingleton(as: UserRemoteDataSource)
class UserRemoteDataSourceImpl implements UserRemoteDataSource {
  final DioClient _dioClient;

  UserRemoteDataSourceImpl(this._dioClient);

  @override
  Future<List<UserModel>> getUsers({
    int page = 1,
    int limit = 20,
    String? search,
    String? role,
    String? department,
  }) async {
    try {
      final queryParams = <String, dynamic>{
        'page': page,
        'limit': limit,
      };

      if (search != null && search.isNotEmpty) {
        queryParams['search'] = search;
      }
      if (role != null && role.isNotEmpty) {
        queryParams['role'] = role;
      }
      if (department != null && department.isNotEmpty) {
        queryParams['department'] = department;
      }

      final response = await _dioClient.get(
        ApiEndpoints.users,
        queryParameters: queryParams,
      );

      final body = _parseBody(response, errorMessage: 'Failed to fetch users');
      final usersJson = _extractList(body, preferredKeys: ['users', 'data']);
      return usersJson.map((json) => UserModel.fromJson(_ensureMap(json))).toList();
    } catch (e) {
      if (e is AppException) rethrow;
      throw ServerException(message: e.toString());
    }
  }

  @override
  Future<UserModel> getUserById(int id) async {
    try {
      final response = await _dioClient.get('${ApiEndpoints.users}/$id');
      final body = _parseBody(response, errorMessage: 'User not found');
      final data = _extractData(body);
      return UserModel.fromJson(data);
    } catch (e) {
      if (e is AppException) rethrow;
      throw ServerException(message: e.toString());
    }
  }

  @override
  Future<UserModel> updateUser(int id, Map<String, dynamic> data) async {
    try {
      final response = await _dioClient.put(
        '${ApiEndpoints.users}/$id',
        data: data,
      );
      final body = _parseBody(response, errorMessage: 'Failed to update user');
      final payload = _extractData(body);
      return UserModel.fromJson(payload);
    } catch (e) {
      if (e is AppException) rethrow;
      throw ServerException(message: e.toString());
    }
  }

  @override
  Future<void> deleteUser(int id) async {
    try {
      final response = await _dioClient.delete('${ApiEndpoints.users}/$id');
      if (response.statusCode != null && response.statusCode! >= 400) {
        final body = _mapOrNull(response.data);
        throw ServerException(
          message: body?['message']?.toString() ?? 'Failed to delete user',
          code: response.statusCode,
        );
      }
    } catch (e) {
      if (e is AppException) rethrow;
      throw ServerException(message: e.toString());
    }
  }

  @override
  Future<List<UserModel>> searchUsers(String query) async {
    try {
      final response = await _dioClient.get(
        '${ApiEndpoints.users}/search',
        queryParameters: {'q': query},
      );
      final body = _parseBody(response, errorMessage: 'Search failed');
      final usersJson = _extractList(body, preferredKeys: ['results', 'data']);
      return usersJson.map((json) => UserModel.fromJson(_ensureMap(json))).toList();
    } catch (e) {
      if (e is AppException) rethrow;
      throw ServerException(message: e.toString());
    }
  }

  @override
  Future<List<UserModel>> getStaffUsers() async {
    try {
      final response = await _dioClient.get('${ApiEndpoints.users}/staff');
      final body = _parseBody(response, errorMessage: 'Failed to fetch staff users');
      final usersJson = _extractList(body, preferredKeys: ['staff', 'data']);
      return usersJson.map((json) => UserModel.fromJson(_ensureMap(json))).toList();
    } catch (e) {
      if (e is AppException) rethrow;
      throw ServerException(message: e.toString());
    }
  }

  @override
  Future<UserModel> updateUserRole(int id, String role) async {
    try {
      final response = await _dioClient.put(
        '${ApiEndpoints.users}/$id/role',
        data: {'role': role},
      );
      final body = _parseBody(response, errorMessage: 'Failed to update user role');
      final payload = _extractData(body);
      return UserModel.fromJson(payload);
    } catch (e) {
      if (e is AppException) rethrow;
      throw ServerException(message: e.toString());
    }
  }

  @override
  Future<UserModel> updateUserStatus(int id, bool isActive) async {
    try {
      final response = await _dioClient.put(
        '${ApiEndpoints.users}/$id/status',
        data: {'is_active': isActive},
      );
      final body = _parseBody(response, errorMessage: 'Failed to update user status');
      final payload = _extractData(body);
      return UserModel.fromJson(payload);
    } catch (e) {
      if (e is AppException) rethrow;
      throw ServerException(message: e.toString());
    }
  }

  Map<String, dynamic> _parseBody(Response response, {required String errorMessage}) {
    if (response.statusCode != null && response.statusCode! >= 400) {
      final body = _mapOrNull(response.data);
      throw ServerException(
        message: body?['message']?.toString() ?? errorMessage,
        code: response.statusCode,
      );
    }

    final map = _mapOrNull(response.data);
    if (map == null) {
      throw ServerException(message: 'Unexpected response format', code: response.statusCode);
    }
    return map;
  }

  Map<String, dynamic>? _mapOrNull(dynamic value) {
    if (value is Map<String, dynamic>) {
      return value;
    }
    if (value is Map) {
      return value.map((key, value) => MapEntry(key.toString(), value));
    }
    return null;
  }

  Map<String, dynamic> _extractData(Map<String, dynamic> body) {
    final data = body['data'];
    if (data is Map<String, dynamic>) {
      return data;
    }
    if (body.containsKey('user') && body['user'] is Map<String, dynamic>) {
      return Map<String, dynamic>.from(body['user'] as Map);
    }
    return body;
      throw ServerException(message: 'Unexpected data format', code: null);
  }

  List<dynamic> _extractList(
    Map<String, dynamic> body, {
    List<String> preferredKeys = const ['data'],
  }) {
    for (final key in preferredKeys) {
      final value = body[key];
      if (value is List) {
        return value;
      }
      if (value is Map && value['data'] is List) {
        return List<dynamic>.from(value['data'] as List);
      }
    }

    if (body['data'] is List) {
      return List<dynamic>.from(body['data'] as List);
    }
    if (body['results'] is List) {
      return List<dynamic>.from(body['results'] as List);
    }

    throw ServerException(message: 'Unexpected list response format', code: null);
  }

  Map<String, dynamic> _ensureMap(dynamic value) {
    if (value is Map<String, dynamic>) {
      return value;
    }
    if (value is Map) {
      return value.map((key, value) => MapEntry(key.toString(), value));
    }
    throw ServerException(message: 'Unexpected item format', code: null);
  }
}
