import 'dart:convert';

import 'package:injectable/injectable.dart';
import 'package:sqflite/sqflite.dart';

import '../../core/constants/app_constants.dart';
import '../../core/database/database_service.dart';
import '../../core/storage/local_storage_service.dart';
import '../models/message_model.dart';

abstract class MessageLocalDataSource {
  Future<List<ConversationModel>> getConversations({int limit = 20, int offset = 0});
  Future<ConversationModel?> getConversation(int id);
  Future<void> cacheConversations(List<ConversationModel> conversations);

  Future<List<MessageModel>> getMessages(
    int conversationId, {
    int limit = AppConstants.defaultPageSize,
    int offset = 0,
  });

  Future<void> cacheMessages(int conversationId, List<MessageModel> messages);
  Future<void> upsertMessage(MessageModel message);
  Future<MessageModel> insertPendingMessage(MessageModel message);
  Future<void> removeMessage(String cacheId);
}

@LazySingleton(as: MessageLocalDataSource)
class MessageLocalDataSourceImpl implements MessageLocalDataSource {
  MessageLocalDataSourceImpl(this._databaseService, this._localStorage);

  final DatabaseService _databaseService;
  final LocalStorageService _localStorage;

  @override
  Future<List<ConversationModel>> getConversations({
    int limit = 20,
    int offset = 0,
  }) async {
    final rows = await _databaseService.query(
      'conversations_cache',
      orderBy: 'updated_at DESC',
      limit: limit,
      offset: offset,
    );

    if (rows.isEmpty) {
      final cached = _localStorage.getCachedConversations();
      if (cached != null) {
        try {
          final decoded = jsonDecode(cached) as List<dynamic>;
          return decoded
              .whereType<Map<String, dynamic>>()
              .map(ConversationModel.fromJson)
              .toList();
        } catch (_) {
          return const [];
        }
      }
      return const [];
    }

    return rows
        .where((row) => row['data'] != null)
        .map((row) => ConversationModel.fromJson(
              _decodeMap(row['data']),
            ))
        .toList();
  }

  @override
  Future<ConversationModel?> getConversation(int id) async {
    final rows = await _databaseService.query(
      'conversations_cache',
      where: 'id = ?',
      whereArgs: [id.toString()],
      limit: 1,
    );

    if (rows.isEmpty || rows.first['data'] == null) {
      return null;
    }

    return ConversationModel.fromJson(
      _decodeMap(rows.first['data']),
    );
  }

  @override
  Future<void> cacheConversations(List<ConversationModel> conversations) async {
    if (conversations.isEmpty) {
      return;
    }

    await _databaseService.transaction((txn) async {
      for (final conversation in conversations) {
        final payload = conversation.toJson();
        await txn.insert(
          'conversations_cache',
          {
            'id': conversation.id.toString(),
            'data': jsonEncode(payload),
            'updated_at':
                (conversation.updatedAt).toIso8601String(),
          },
          conflictAlgorithm: ConflictAlgorithm.replace,
        );
      }
    });

    try {
      await _localStorage.cacheConversations(
        jsonEncode(conversations.map((c) => c.toJson()).toList()),
      );
    } catch (_) {
      // ignore SharedPreferences write failures
    }
  }

  @override
  Future<List<MessageModel>> getMessages(
    int conversationId, {
    int limit = AppConstants.defaultPageSize,
    int offset = 0,
  }) async {
    final rows = await _databaseService.query(
      'messages_cache',
      where: 'conversation_id = ?',
      whereArgs: [conversationId.toString()],
      orderBy: 'updated_at DESC',
      limit: limit,
      offset: offset,
    );

    if (rows.isEmpty) {
      final cached = _localStorage.getCachedMessages(conversationId.toString());
      if (cached != null) {
        try {
          final decoded = jsonDecode(cached) as List<dynamic>;
          return decoded
              .whereType<Map<String, dynamic>>()
              .map(MessageModel.fromJson)
              .toList();
        } catch (_) {
          return const [];
        }
      }
      return const [];
    }

    return rows
        .where((row) => row['data'] != null)
        .map((row) => MessageModel.fromJson(_decodeMap(row['data'])))
        .toList()
        .reversed
        .toList();
  }

  @override
  Future<void> cacheMessages(int conversationId, List<MessageModel> messages) async {
    await _databaseService.transaction((txn) async {
      await txn.delete(
        'messages_cache',
        where: 'conversation_id = ?',
        whereArgs: [conversationId.toString()],
      );

      for (final message in messages) {
        final cacheId = message.localId ?? message.id.toString();
        final payload = message.toJson();
        await txn.insert(
          'messages_cache',
          {
            'id': cacheId,
            'conversation_id': conversationId.toString(),
            'data': jsonEncode(payload),
            'updated_at':
                (message.updatedAt).toIso8601String(),
          },
          conflictAlgorithm: ConflictAlgorithm.replace,
        );
      }
    });

    try {
      await _localStorage.cacheMessages(
        conversationId.toString(),
        jsonEncode(messages.map((m) => m.toJson()).toList()),
      );
    } catch (_) {
      // ignore cache write errors
    }
  }

  @override
  Future<void> upsertMessage(MessageModel message) async {
    final cacheId = message.localId ?? message.id.toString();
    await _databaseService.insert(
      'messages_cache',
      {
        'id': cacheId,
        'conversation_id': message.conversationId.toString(),
        'data': jsonEncode(message.toJson()),
        'updated_at': message.updatedAt.toIso8601String(),
      },
    );

    try {
      final existing = await getMessages(message.conversationId);
      final filtered = existing.where((m) => (m.localId ?? m.id.toString()) != cacheId).toList();
      filtered.add(message);
      filtered.sort((a, b) => a.createdAt.compareTo(b.createdAt));
      await _localStorage.cacheMessages(
        message.conversationId.toString(),
        jsonEncode(filtered.map((m) => m.toJson()).toList()),
      );
    } catch (_) {
      // ignore cache errors
    }
  }

  @override
  Future<MessageModel> insertPendingMessage(MessageModel message) async {
    final cacheId = message.localId ?? 'local_${message.id}';
    final persisted = MessageModel.fromEntity(
      message.copyWith(localId: cacheId),
    );

    await upsertMessage(persisted);

    return message;
  }

  @override
  Future<void> removeMessage(String cacheId) async {
    await _databaseService.delete(
      'messages_cache',
      where: 'id = ?',
      whereArgs: [cacheId],
    );
  }

  Map<String, dynamic> _decodeMap(dynamic value) {
    if (value is Map<String, dynamic>) {
      return value;
    }
    if (value is String) {
      final decoded = jsonDecode(value);
      if (decoded is Map<String, dynamic>) {
        return decoded;
      }
      if (decoded is Map) {
        return decoded.map((key, value) => MapEntry(key.toString(), value));
      }
    }
    if (value is Map) {
      return value.map((key, value) => MapEntry(key.toString(), value));
    }
    return <String, dynamic>{};
  }
}
