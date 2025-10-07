import 'dart:convert';

import 'package:dartz/dartz.dart';
import 'package:injectable/injectable.dart';

import '../../core/constants/app_constants.dart';
import '../../core/errors/exceptions.dart';
import '../../core/errors/failures.dart';
import '../../core/sync/background_sync_service.dart';
import '../../core/sync/sync_service.dart';
import '../../core/storage/secure_storage_service.dart';
import '../../domain/entities/message.dart';
import '../../domain/repositories/message_repository.dart';
import '../datasources/message_local_datasource.dart';
import '../datasources/message_remote_datasource.dart';
import '../models/message_model.dart';

@LazySingleton(as: MessageRepository)
class MessageRepositoryImpl implements MessageRepository {
  final MessageRemoteDataSource _remoteDataSource;
  final MessageLocalDataSource _localDataSource;
  final ConnectivityService _connectivityService;
  final OfflineQueueManager _offlineQueueManager;
  final SecureStorageService _secureStorage;

  MessageRepositoryImpl(
    this._remoteDataSource,
    this._localDataSource,
    this._connectivityService,
    this._offlineQueueManager,
    this._secureStorage,
  );

  @override
  Future<Either<Failure, List<Conversation>>> getConversations({int page = 1, int limit = 20}) async {
    try {
      final offset = (page - 1) * limit;
      final cachedConversations = await _localDataSource.getConversations(
        limit: limit,
        offset: offset,
      );

      if (!_connectivityService.isConnected) {
        if (cachedConversations.isNotEmpty) {
          return Right(cachedConversations);
        }
        return Left(NetworkFailure(message: AppConstants.networkErrorMessage));
      }

      try {
        final conversations = await _remoteDataSource.getConversations(
          page: page,
          limit: limit,
        );
        await _localDataSource.cacheConversations(conversations);
        return Right(conversations);
      } catch (e) {
        if (cachedConversations.isNotEmpty) {
          return Right(cachedConversations);
        }
        rethrow;
      }
    } on NetworkException catch (e) {
      return Left(NetworkFailure(message: e.message, code: e.code));
    } on ServerException catch (e) {
      return Left(ServerFailure(message: e.message, code: e.code));
    } on AuthException catch (e) {
      return Left(AuthFailure(message: e.message, code: e.code));
    } catch (e) {
      return Left(UnknownFailure(message: e.toString()));
    }
  }

  @override
  Future<Either<Failure, Conversation>> getConversation(int id) async {
    try {
      final cached = await _localDataSource.getConversation(id);

      if (!_connectivityService.isConnected) {
        if (cached != null) {
          return Right(cached);
        }
        return Left(NetworkFailure(message: AppConstants.networkErrorMessage));
      }

      try {
        final conversation = await _remoteDataSource.getConversation(id);
        await _localDataSource.cacheConversations([conversation]);
        return Right(conversation);
      } catch (e) {
        if (cached != null) {
          return Right(cached);
        }
        rethrow;
      }
    } on NetworkException catch (e) {
      return Left(NetworkFailure(message: e.message, code: e.code));
    } on ServerException catch (e) {
      return Left(ServerFailure(message: e.message, code: e.code));
    } on AuthException catch (e) {
      return Left(AuthFailure(message: e.message, code: e.code));
    } catch (e) {
      return Left(UnknownFailure(message: e.toString()));
    }
  }

  @override
  Future<Either<Failure, Conversation>> createConversation(
    List<int> participantIds, {
    String? title,
    bool isGroup = false,
  }) async {
    try {
      final request = CreateConversationRequest(
        participantIds: participantIds,
        title: title,
        isGroup: isGroup,
      );
      final conversation = await _remoteDataSource.createConversation(request);
      return Right(conversation);
    } on ValidationException catch (e) {
      return Left(ValidationFailure(message: e.message, code: e.code, errors: e.errors));
    } on NetworkException catch (e) {
      return Left(NetworkFailure(message: e.message, code: e.code));
    } on ServerException catch (e) {
      return Left(ServerFailure(message: e.message, code: e.code));
    } on AuthException catch (e) {
      return Left(AuthFailure(message: e.message, code: e.code));
    } catch (e) {
      return Left(UnknownFailure(message: e.toString()));
    }
  }

  @override
  Future<Either<Failure, void>> deleteConversation(int id) async {
    try {
      await _remoteDataSource.deleteConversation(id);
      return const Right(null);
    } on NetworkException catch (e) {
      return Left(NetworkFailure(message: e.message, code: e.code));
    } on ServerException catch (e) {
      return Left(ServerFailure(message: e.message, code: e.code));
    } on AuthException catch (e) {
      return Left(AuthFailure(message: e.message, code: e.code));
    } catch (e) {
      return Left(UnknownFailure(message: e.toString()));
    }
  }

  @override
  Future<Either<Failure, List<Message>>> getMessages(int conversationId, {int page = 1, int limit = 50}) async {
    try {
      final offset = (page - 1) * limit;
      final cached = await _localDataSource.getMessages(
        conversationId,
        limit: limit,
        offset: offset,
      );

      if (!_connectivityService.isConnected) {
        return Right(cached);
      }

      try {
        final messages = await _remoteDataSource.getMessages(
          conversationId,
          page: page,
          limit: limit,
        );
        await _localDataSource.cacheMessages(conversationId, messages);
        return Right(messages);
      } catch (e) {
        if (cached.isNotEmpty) {
          return Right(cached);
        }
        rethrow;
      }
    } on NetworkException catch (e) {
      return Left(NetworkFailure(message: e.message, code: e.code));
    } on ServerException catch (e) {
      return Left(ServerFailure(message: e.message, code: e.code));
    } on AuthException catch (e) {
      return Left(AuthFailure(message: e.message, code: e.code));
    } catch (e) {
      return Left(UnknownFailure(message: e.toString()));
    }
  }

  @override
  Future<Either<Failure, Message>> sendMessage(
    int conversationId,
    String content, {
    MessageType type = MessageType.text,
    int? replyToId,
    List<String>? attachmentPaths,
  }) async {
    try {
      final request = SendMessageRequest(
        conversationId: conversationId,
        content: content,
        type: type,
        replyToId: replyToId,
        attachmentPaths: attachmentPaths,
      );
      final isOnline = _connectivityService.isConnected;

      final hasAttachments = attachmentPaths != null && attachmentPaths.isNotEmpty;
      if (!isOnline && hasAttachments) {
        return Left(
          NetworkFailure(message: AppConstants.networkErrorMessage),
        );
      }

      if (isOnline) {
        try {
          final message = await _remoteDataSource.sendMessage(request);
          await _localDataSource.upsertMessage(MessageModel.fromEntity(message));
          return Right(message);
        } on NetworkException catch (_) {
          // fall back to offline queue below
        }
      }

      final pending = await _queueOfflineMessage(
        request: request,
        type: type,
      );
      return Right(pending);
    } on ValidationException catch (e) {
      return Left(ValidationFailure(message: e.message, code: e.code, errors: e.errors));
    } on NetworkException catch (e) {
      final hasAttachments = attachmentPaths != null && attachmentPaths.isNotEmpty;
      if (hasAttachments) {
        return Left(NetworkFailure(message: e.message, code: e.code));
      }
      final pending = await _queueOfflineMessage(
        request: SendMessageRequest(
          conversationId: conversationId,
          content: content,
          type: type,
          replyToId: replyToId,
          attachmentPaths: attachmentPaths,
        ),
        type: type,
      );
      return Right(pending);
    } on ServerException catch (e) {
      return Left(ServerFailure(message: e.message, code: e.code));
    } on AuthException catch (e) {
      return Left(AuthFailure(message: e.message, code: e.code));
    } catch (e) {
      return Left(UnknownFailure(message: e.toString()));
    }
  }

  @override
  Future<Either<Failure, Message>> updateMessage(int id, String content) async {
    try {
      final message = await _remoteDataSource.updateMessage(id, content);
      await _localDataSource.upsertMessage(MessageModel.fromEntity(message));
      return Right(message);
    } on ValidationException catch (e) {
      return Left(ValidationFailure(message: e.message, code: e.code, errors: e.errors));
    } on NetworkException catch (e) {
      return Left(NetworkFailure(message: e.message, code: e.code));
    } on ServerException catch (e) {
      return Left(ServerFailure(message: e.message, code: e.code));
    } on AuthException catch (e) {
      return Left(AuthFailure(message: e.message, code: e.code));
    } catch (e) {
      return Left(UnknownFailure(message: e.toString()));
    }
  }

  @override
  Future<Either<Failure, void>> deleteMessage(int id) async {
    try {
      await _remoteDataSource.deleteMessage(id);
      await _localDataSource.removeMessage(id.toString());
      return const Right(null);
    } on NetworkException catch (e) {
      return Left(NetworkFailure(message: e.message, code: e.code));
    } on ServerException catch (e) {
      return Left(ServerFailure(message: e.message, code: e.code));
    } on AuthException catch (e) {
      return Left(AuthFailure(message: e.message, code: e.code));
    } catch (e) {
      return Left(UnknownFailure(message: e.toString()));
    }
  }

  @override
  Future<Either<Failure, void>> markMessageAsRead(int messageId) async {
    try {
      await _remoteDataSource.markMessageAsRead(messageId);
      return const Right(null);
    } on NetworkException catch (e) {
      return Left(NetworkFailure(message: e.message, code: e.code));
    } on ServerException catch (e) {
      return Left(ServerFailure(message: e.message, code: e.code));
    } on AuthException catch (e) {
      return Left(AuthFailure(message: e.message, code: e.code));
    } catch (e) {
      return Left(UnknownFailure(message: e.toString()));
    }
  }

  @override
  Future<Either<Failure, void>> markConversationAsRead(int conversationId) async {
    try {
      await _remoteDataSource.markConversationAsRead(conversationId);
      return const Right(null);
    } on NetworkException catch (e) {
      return Left(NetworkFailure(message: e.message, code: e.code));
    } on ServerException catch (e) {
      return Left(ServerFailure(message: e.message, code: e.code));
    } on AuthException catch (e) {
      return Left(AuthFailure(message: e.message, code: e.code));
    } catch (e) {
      return Left(UnknownFailure(message: e.toString()));
    }
  }

  Future<MessageModel> _queueOfflineMessage({
    required SendMessageRequest request,
    required MessageType type,
  }) async {
    final now = DateTime.now();
    final localId = 'local_${now.microsecondsSinceEpoch}';
    final senderId = await _getCurrentUserId() ?? 0;

    final pending = MessageModel(
      id: -now.millisecondsSinceEpoch,
      conversationId: request.conversationId,
      senderId: senderId,
      senderModel: null,
      content: request.content,
      type: type,
      status: MessageStatus.sending,
      createdAt: now,
      updatedAt: now,
      readAt: null,
      attachmentModels: const [],
      replyToModel: null,
      isEdited: false,
      editedAt: null,
      localIdValue: localId,
    );

    await _localDataSource.insertPendingMessage(pending);

    final payload = request.toJson()
      ..remove('attachmentPaths')
      ..['local_id'] = localId;

    await _offlineQueueManager.queueOfflineOperation(
      'messages',
      SyncOperation.create,
      payload,
    );

    return pending;
  }

  Future<int?> _getCurrentUserId() async {
    try {
      final raw = await _secureStorage.getUserData();
      if (raw == null) {
        return null;
      }
      final decoded = jsonDecode(raw);
      if (decoded is Map<String, dynamic>) {
        final value = decoded['id'];
        if (value is num) {
          return value.toInt();
        }
        if (value is String) {
          return int.tryParse(value);
        }
      }
    } catch (_) {
      return null;
    }
    return null;
  }

  @override
  Future<Either<Failure, String>> uploadAttachment(String filePath) async {
    try {
      final url = await _remoteDataSource.uploadAttachment(filePath);
      return Right(url);
    } on NetworkException catch (e) {
      return Left(NetworkFailure(message: e.message, code: e.code));
    } on ServerException catch (e) {
      return Left(ServerFailure(message: e.message, code: e.code));
    } on AuthException catch (e) {
      return Left(AuthFailure(message: e.message, code: e.code));
    } catch (e) {
      return Left(UnknownFailure(message: e.toString()));
    }
  }

  @override
  Future<Either<Failure, void>> sendTypingStatus(
    int conversationId,
    bool isTyping,
  ) async {
    try {
      if (!_connectivityService.isConnected) {
        return const Right(null);
      }
      await _remoteDataSource.sendTypingStatus(conversationId, isTyping);
      return const Right(null);
    } on NetworkException catch (e) {
      return Left(NetworkFailure(message: e.message, code: e.code));
    } on ServerException catch (e) {
      return Left(ServerFailure(message: e.message, code: e.code));
    } on AuthException catch (e) {
      return Left(AuthFailure(message: e.message, code: e.code));
    } catch (e) {
      return Left(UnknownFailure(message: e.toString()));
    }
  }

  @override
  Future<Either<Failure, bool>> fetchTypingStatus(int conversationId) async {
    try {
      if (!_connectivityService.isConnected) {
        return const Right(false);
      }
      final status = await _remoteDataSource.fetchTypingStatus(conversationId);
      return Right(status);
    } on NetworkException catch (e) {
      return Left(NetworkFailure(message: e.message, code: e.code));
    } on ServerException catch (e) {
      return Left(ServerFailure(message: e.message, code: e.code));
    } on AuthException catch (e) {
      return Left(AuthFailure(message: e.message, code: e.code));
    } catch (e) {
      return Left(UnknownFailure(message: e.toString()));
    }
  }
}
