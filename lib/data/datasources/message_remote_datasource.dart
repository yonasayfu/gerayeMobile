import 'package:dio/dio.dart';
import 'package:injectable/injectable.dart';

import '../../core/constants/api_endpoints.dart';
import '../../core/errors/exceptions.dart';
import '../../core/network/dio_client.dart';
import '../models/message_model.dart';

abstract class MessageRemoteDataSource {
  Future<List<ConversationModel>> getConversations({
    int page = 1,
    int limit = 20,
  });
  Future<ConversationModel> getConversation(int id);
  Future<ConversationModel> createConversation(
    CreateConversationRequest request,
  );
  Future<void> deleteConversation(int id);

  Future<List<MessageModel>> getMessages(
    int conversationId, {
    int page = 1,
    int limit = 50,
  });
  Future<MessageModel> sendMessage(SendMessageRequest request);
  Future<MessageModel> updateMessage(int id, String content);
  Future<void> deleteMessage(int id);
  Future<void> markMessageAsRead(int messageId);
  Future<void> markConversationAsRead(int conversationId);

  Future<String> uploadAttachment(String filePath);
  Future<void> sendTypingStatus(int conversationId, bool isTyping);
  Future<bool> fetchTypingStatus(int conversationId);
}

@LazySingleton(as: MessageRemoteDataSource)
class MessageRemoteDataSourceImpl implements MessageRemoteDataSource {
  final DioClient _dioClient;

  MessageRemoteDataSourceImpl(this._dioClient);

  @override
  Future<List<ConversationModel>> getConversations({
    int page = 1,
    int limit = 20,
  }) async {
    try {
      final response = await _dioClient.get(
        ApiEndpoints.conversations,
        queryParameters: {'page': page, 'limit': limit},
      );
      final body = _parseBody(
        response,
        errorMessage: 'Failed to fetch conversations',
      );
      final conversations = _extractList(
        body,
        preferredKeys: ['conversations', 'data'],
      );
      return conversations
          .map((json) => ConversationModel.fromJson(_ensureMap(json)))
          .toList();
    } catch (e) {
      if (e is AppException) rethrow;
      throw ServerException(message: e.toString());
    }
  }

  @override
  Future<ConversationModel> getConversation(int id) async {
    try {
      final response = await _dioClient.get(
        '${ApiEndpoints.conversations}/$id',
      );
      final body = _parseBody(response, errorMessage: 'Conversation not found');
      final data = _extractData(body);
      return ConversationModel.fromJson(data);
    } catch (e) {
      if (e is AppException) rethrow;
      throw ServerException(message: e.toString());
    }
  }

  @override
  Future<ConversationModel> createConversation(
    CreateConversationRequest request,
  ) async {
    try {
      final response = await _dioClient.post(
        ApiEndpoints.conversations,
        data: request.toJson(),
      );
      final body = _parseBody(
        response,
        errorMessage: 'Failed to create conversation',
      );
      final data = _extractData(body);
      return ConversationModel.fromJson(data);
    } catch (e) {
      if (e is AppException) rethrow;
      throw ServerException(message: e.toString());
    }
  }

  @override
  Future<void> deleteConversation(int id) async {
    try {
      final response = await _dioClient.delete(
        '${ApiEndpoints.conversations}/$id',
      );
      _ensureSuccess(response, errorMessage: 'Failed to delete conversation');
    } catch (e) {
      if (e is AppException) rethrow;
      throw ServerException(message: e.toString());
    }
  }

  @override
  Future<List<MessageModel>> getMessages(
    int conversationId, {
    int page = 1,
    int limit = 50,
  }) async {
    try {
      final response = await _dioClient.get(
        '${ApiEndpoints.conversations}/$conversationId/messages',
        queryParameters: {'page': page, 'limit': limit},
      );
      final body = _parseBody(
        response,
        errorMessage: 'Failed to fetch messages',
      );
      final messagesJson = _extractList(
        body,
        preferredKeys: ['messages', 'data'],
      );
      return messagesJson
          .map((json) => MessageModel.fromJson(_ensureMap(json)))
          .toList();
    } catch (e) {
      if (e is AppException) rethrow;
      throw ServerException(message: e.toString());
    }
  }

  @override
  Future<MessageModel> sendMessage(SendMessageRequest request) async {
    try {
      final response = await _dioClient.post(
        ApiEndpoints.messages,
        data: request.toJson(),
      );
      final body = _parseBody(response, errorMessage: 'Failed to send message');
      final data = _extractData(body);
      return MessageModel.fromJson(data);
    } catch (e) {
      if (e is AppException) rethrow;
      throw ServerException(message: e.toString());
    }
  }

  @override
  Future<MessageModel> updateMessage(int id, String content) async {
    try {
      final response = await _dioClient.put(
        '${ApiEndpoints.messages}/$id',
        data: {'content': content},
      );
      final body = _parseBody(
        response,
        errorMessage: 'Failed to update message',
      );
      final data = _extractData(body);
      return MessageModel.fromJson(data);
    } catch (e) {
      if (e is AppException) rethrow;
      throw ServerException(message: e.toString());
    }
  }

  @override
  Future<void> deleteMessage(int id) async {
    try {
      final response = await _dioClient.delete('${ApiEndpoints.messages}/$id');
      _ensureSuccess(response, errorMessage: 'Failed to delete message');
    } catch (e) {
      if (e is AppException) rethrow;
      throw ServerException(message: e.toString());
    }
  }

  @override
  Future<void> markMessageAsRead(int messageId) async {
    try {
      final response = await _dioClient.post(
        '${ApiEndpoints.messages}/$messageId/read',
      );
      _ensureSuccess(response, errorMessage: 'Failed to mark message as read');
    } catch (e) {
      if (e is AppException) rethrow;
      throw ServerException(message: e.toString());
    }
  }

  @override
  Future<void> markConversationAsRead(int conversationId) async {
    try {
      final response = await _dioClient.post(
        '${ApiEndpoints.conversations}/$conversationId/read',
      );
      _ensureSuccess(
        response,
        errorMessage: 'Failed to mark conversation as read',
      );
    } catch (e) {
      if (e is AppException) rethrow;
      throw ServerException(message: e.toString());
    }
  }

  @override
  Future<String> uploadAttachment(String filePath) async {
    try {
      final fileName = filePath.split('/').last;
      final formData = FormData.fromMap({
        'file': await MultipartFile.fromFile(
          filePath,
          filename: fileName,
        ),
      });

      final response = await _dioClient.post(
        ApiEndpoints.uploadFile,
        data: formData,
        options: Options(contentType: 'multipart/form-data'),
      );

      final body = _parseBody(
        response,
        errorMessage: 'Failed to upload attachment',
      );
      final data = _extractData(body);

      final url = data['url'] ?? data['file_url'] ?? data['path'];
      if (url is String && url.isNotEmpty) {
        return url;
      }

      throw ServerException(
        message: 'Upload response missing file URL',
        code: response.statusCode,
      );
    } catch (e) {
      if (e is AppException) rethrow;
      throw ServerException(message: e.toString());
    }
  }

  @override
  Future<void> sendTypingStatus(int conversationId, bool isTyping) async {
    try {
      await _dioClient.post(
        ApiEndpoints.typing,
        data: {
          'conversation_id': conversationId,
          'is_typing': isTyping,
        },
      );
    } catch (e) {
      if (e is AppException) rethrow;
      throw ServerException(message: e.toString());
    }
  }

  @override
  Future<bool> fetchTypingStatus(int conversationId) async {
    try {
      final endpoint = ApiEndpoints.typingStatus.replaceAll(
        '{user}',
        conversationId.toString(),
      );
      final response = await _dioClient.get(endpoint);
      final body = _parseBody(
        response,
        errorMessage: 'Failed to fetch typing status',
      );
      final data = _extractData(body);
      final value = data['is_typing'] ?? body['is_typing'];
      if (value is bool) {
        return value;
      }
      if (value is String) {
        return value.toLowerCase() == 'true';
      }
      return false;
    } catch (e) {
      if (e is AppException) rethrow;
      throw ServerException(message: e.toString());
    }
  }

  Map<String, dynamic> _parseBody(
    Response response, {
    required String errorMessage,
  }) {
    if (response.statusCode != null && response.statusCode! >= 400) {
      final body = _mapOrNull(response.data);
      throw ServerException(
        message: body?['message']?.toString() ?? errorMessage,
        code: response.statusCode,
      );
    }

    final map = _mapOrNull(response.data);
    if (map == null) {
      throw ServerException(
        message: 'Unexpected response format',
        code: response.statusCode,
      );
    }
    return map;
  }

  void _ensureSuccess(Response response, {required String errorMessage}) {
    if (response.statusCode != null && response.statusCode! >= 400) {
      final body = _mapOrNull(response.data);
      throw ServerException(
        message: body?['message']?.toString() ?? errorMessage,
        code: response.statusCode,
      );
    }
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
    if (body['message'] is Map<String, dynamic>) {
      return Map<String, dynamic>.from(body['message'] as Map);
    }
    if (data is Map) {
      return data.map((key, value) => MapEntry(key.toString(), value));
    }
    return body.map((key, value) => MapEntry(key.toString(), value));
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

    throw ServerException(
      message: 'Unexpected list response format',
      code: null,
    );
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
