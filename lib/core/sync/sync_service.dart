import 'dart:async';
import 'dart:convert';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:injectable/injectable.dart';
import 'package:sqflite/sqflite.dart';

import '../database/database_service.dart';
import '../network/dio_client.dart';
import '../storage/local_storage_service.dart';
import 'conflict_resolution_service.dart';

enum SyncStatus {
  pending(0),
  synced(1),
  failed(2),
  conflict(3);

  const SyncStatus(this.value);
  final int value;

  static SyncStatus fromValue(int value) {
    return SyncStatus.values.firstWhere((e) => e.value == value);
  }
}

enum SyncOperation { create, update, delete }

@singleton
class SyncService {
  final DatabaseService _databaseService;
  final DioClient _dioClient;
  final LocalStorageService _localStorage;
  final Connectivity _connectivity;
  final ConflictResolutionService _conflictResolver;

  SyncService(
    this._databaseService,
    this._dioClient,
    this._localStorage,
    this._connectivity,
    this._conflictResolver,
  );

  static const String _lastSyncKey = 'last_sync_timestamp';
  static const String _syncInProgressKey = 'sync_in_progress';

  // Sync status stream
  final _syncStatusController = StreamController<SyncProgress>.broadcast();
  Stream<SyncProgress> get syncStatusStream => _syncStatusController.stream;

  Future<bool> get isOnline async {
    final connectivityResult = await _connectivity.checkConnectivity();
    return connectivityResult != ConnectivityResult.none;
  }

  Future<bool> get isSyncInProgress async {
    return _localStorage.getBool(_syncInProgressKey) ?? false;
  }

  Future<DateTime?> get lastSyncTime async {
    final timestamp = _localStorage.getString(_lastSyncKey);
    return timestamp != null ? DateTime.parse(timestamp) : null;
  }

  // Main sync method
  Future<SyncResult> syncAll({bool force = false}) async {
    if (await isSyncInProgress && !force) {
      return SyncResult(success: false, message: 'Sync already in progress');
    }

    if (!await isOnline) {
      return SyncResult(success: false, message: 'No internet connection');
    }

    await _localStorage.setBool(_syncInProgressKey, true);
    _syncStatusController.add(SyncProgress(isInProgress: true, progress: 0.0));

    try {
      final result = await _performSync();
      await _localStorage.setString(
        _lastSyncKey,
        DateTime.now().toIso8601String(),
      );
      return result;
    } catch (e) {
      return SyncResult(success: false, message: e.toString());
    } finally {
      await _localStorage.setBool(_syncInProgressKey, false);
      _syncStatusController.add(
        SyncProgress(isInProgress: false, progress: 1.0),
      );
    }
  }

  Future<SyncResult> _performSync() async {
    final results = <String, bool>{};
    double progress = 0.0;
    const totalSteps = 6;

    try {
      // Step 1: Sync pending local changes to server
      _syncStatusController.add(
        SyncProgress(
          isInProgress: true,
          progress: progress,
          currentOperation: 'Uploading local changes...',
        ),
      );
      results['upload'] = await _syncLocalChangesToServer();
      progress += 1 / totalSteps;

      // Step 2: Download server changes
      _syncStatusController.add(
        SyncProgress(
          isInProgress: true,
          progress: progress,
          currentOperation: 'Downloading server changes...',
        ),
      );
      results['download'] = await _downloadServerChanges();
      progress += 1 / totalSteps;

      // Step 3: Sync users
      _syncStatusController.add(
        SyncProgress(
          isInProgress: true,
          progress: progress,
          currentOperation: 'Syncing users...',
        ),
      );
      results['users'] = await _syncUsers();
      progress += 1 / totalSteps;

      // Step 4: Sync conversations
      _syncStatusController.add(
        SyncProgress(
          isInProgress: true,
          progress: progress,
          currentOperation: 'Syncing conversations...',
        ),
      );
      results['conversations'] = await _syncConversations();
      progress += 1 / totalSteps;

      // Step 5: Sync messages
      _syncStatusController.add(
        SyncProgress(
          isInProgress: true,
          progress: progress,
          currentOperation: 'Syncing messages...',
        ),
      );
      results['messages'] = await _syncMessages();
      progress += 1 / totalSteps;

      // Step 6: Clean up sync queue
      _syncStatusController.add(
        SyncProgress(
          isInProgress: true,
          progress: progress,
          currentOperation: 'Cleaning up...',
        ),
      );
      await _cleanupSyncQueue();
      progress = 1.0;

      final allSuccessful = results.values.every((success) => success);
      return SyncResult(
        success: allSuccessful,
        message: allSuccessful
            ? 'Sync completed successfully'
            : 'Sync completed with some errors',
        details: results,
      );
    } catch (e) {
      return SyncResult(success: false, message: e.toString());
    }
  }

  Future<bool> _syncLocalChangesToServer() async {
    try {
      final pendingOperations = await _databaseService.query(
        'sync_queue',
        orderBy: 'created_at ASC',
      );

      for (final operation in pendingOperations) {
        await _processSyncOperation(operation);
      }

      return true;
    } catch (e) {
      print('Error syncing local changes: $e');
      return false;
    }
  }

  Future<void> _processSyncOperation(Map<String, dynamic> operation) async {
    try {
      final tableName = operation['table_name'] as String;
      final operationType = operation['operation'] as String;
      final rawData = jsonDecode(operation['data'] as String);
      final data = rawData is Map<String, dynamic>
          ? Map<String, dynamic>.from(rawData)
          : Map<String, dynamic>.from(rawData as Map);

      switch (operationType) {
        case 'create':
          await _syncCreateOperation(tableName, data);
          break;
        case 'update':
          await _syncUpdateOperation(tableName, data);
          break;
        case 'delete':
          await _syncDeleteOperation(tableName, data);
          break;
      }

      // Remove from sync queue on success
      await _databaseService.delete(
        'sync_queue',
        where: 'id = ?',
        whereArgs: [operation['id']],
      );
    } catch (e) {
      // Update retry count and error message
      await _databaseService.update(
        'sync_queue',
        {
          'retry_count': (operation['retry_count'] as int) + 1,
          'last_retry_at': DateTime.now().toIso8601String(),
          'error_message': e.toString(),
        },
        where: 'id = ?',
        whereArgs: [operation['id']],
      );
      rethrow;
    }
  }

  Future<void> _syncCreateOperation(
    String tableName,
    Map<String, dynamic> data,
  ) async {
    switch (tableName) {
      case 'users':
        // Handle user creation sync
        break;
      case 'messages':
        final payload = Map<String, dynamic>.from(data);
        payload.remove('id');
        final localId = payload.remove('local_id') ?? payload.remove('localId');
        payload.remove('attachmentPaths');
        final response = await _dioClient.post('/messages', data: payload);

        if (localId != null) {
          await _databaseService.delete(
            'messages_cache',
            where: 'id = ?',
            whereArgs: [localId.toString()],
          );
        }

        final body = _mapOrNull(response.data);
        final responseData = body?['data'] ?? body?['message'] ?? body;
        if (responseData is Map) {
          await _databaseService.transaction((txn) async {
            await _applyMessageChange(
              txn,
              responseData.map((key, value) => MapEntry(key.toString(), value)),
            );
          });
        }
        break;
      case 'conversations':
        await _dioClient.post('/conversations', data: data);
        break;
      case 'patients':
        final payload = Map<String, dynamic>.from(data)..remove('id');
        await _dioClient.post('/patients', data: payload);
        break;
      case 'visit_services':
        final payload = Map<String, dynamic>.from(data)..remove('id');
        await _dioClient.post('/visit-services', data: payload);
        break;
      case 'inventory_requests':
        final payload = Map<String, dynamic>.from(data)..remove('id');
        await _dioClient.post('/inventory/requests', data: payload);
        break;
      case 'inventory_adjustments':
        final itemId = data['item_id'] ?? data['id'];
        if (itemId == null) {
          return;
        }
        final payload = Map<String, dynamic>.from(data)
          ..remove('id')
          ..remove('item_id');
        await _dioClient.post(
          '/inventory/items/$itemId/adjust-stock',
          data: payload,
        );
        break;
      case 'staff':
      case 'staff_availability':
        final staffId = data['id'];
        if (staffId == null) {
          return;
        }
        final payload = Map<String, dynamic>.from(data)..remove('id');
        await _dioClient.patch('/staff/$staffId', data: payload);
        break;
      case 'visit_actions':
        final id = data['id'];
        final action = (data['action'] as String?) ?? '';
        if (id == null || action.isEmpty) {
          return;
        }

        final payload = Map<String, dynamic>.from(data)
          ..remove('id')
          ..remove('action');

        switch (action) {
          case 'check_in':
            await _dioClient.post(
              '/visit-services/$id/check-in',
              data: _buildVisitActionPayload(payload),
            );
            break;
          case 'check_out':
            await _dioClient.post(
              '/visit-services/$id/check-out',
              data: _buildVisitActionPayload(payload),
            );
            break;
          case 'complete':
            await _dioClient.post(
              '/visit-services/$id/complete',
              data: payload.isEmpty ? <String, dynamic>{} : payload,
            );
            break;
          case 'cancel':
            await _dioClient.delete(
              '/visit-services/$id',
              data: payload.isEmpty ? <String, dynamic>{} : payload,
            );
            break;
        }
        break;
    }
  }

  Map<String, dynamic> _buildVisitActionPayload(Map<String, dynamic> payload) {
    final latitude = (payload['latitude'] as num?)?.toDouble();
    final longitude = (payload['longitude'] as num?)?.toDouble();
    final result = <String, dynamic>{
      'latitude': latitude ?? 0.0,
      'longitude': longitude ?? 0.0,
    };
    if (payload['timestamp'] != null) {
      result['timestamp'] = payload['timestamp'];
    }

    // Preserve any additional client-only metadata for parity (server ignores unknown keys).
    payload.forEach((key, value) {
      if (!result.containsKey(key) && value != null) {
        result[key] = value;
      }
    });

    return result;
  }

  Future<void> _syncUpdateOperation(
    String tableName,
    Map<String, dynamic> data,
  ) async {
    final id = data['id'];
    if (id == null) {
      return;
    }
    switch (tableName) {
      case 'users':
        await _dioClient.put('/users/$id', data: data);
        break;
      case 'messages':
        await _dioClient.put('/messages/$id', data: data);
        break;
      case 'conversations':
        await _dioClient.put('/conversations/$id', data: data);
        break;
      case 'patients':
        final payload = Map<String, dynamic>.from(data)..remove('id');
        await _dioClient.patch('/patients/$id', data: payload);
        break;
      case 'visit_services':
        final payload = Map<String, dynamic>.from(data)..remove('id');
        await _dioClient.patch('/visit-services/$id', data: payload);
        break;
      case 'staff':
      case 'staff_availability':
        final payload = Map<String, dynamic>.from(data)..remove('id');
        await _dioClient.patch('/staff/$id', data: payload);
        break;
      case 'inventory_requests':
        final payload = Map<String, dynamic>.from(data)..remove('id');
        await _dioClient.patch('/inventory/requests/$id', data: payload);
        break;
      case 'inventory_items':
        final payload = Map<String, dynamic>.from(data)..remove('id');
        await _dioClient.patch('/inventory/items/$id', data: payload);
        break;
    }
  }

  Future<void> _syncDeleteOperation(
    String tableName,
    Map<String, dynamic> data,
  ) async {
    final id = data['id'];
    if (id == null) {
      return;
    }
    switch (tableName) {
      case 'users':
        await _dioClient.delete('/users/$id');
        break;
      case 'messages':
        await _dioClient.delete('/messages/$id');
        break;
      case 'conversations':
        await _dioClient.delete('/conversations/$id');
        break;
      case 'patients':
        await _dioClient.delete('/patients/$id');
        break;
      case 'visit_services':
        await _dioClient.delete('/visit-services/$id');
        break;
      case 'inventory_requests':
        await _dioClient.delete('/inventory/requests/$id');
        break;
    }
  }

  Future<bool> _downloadServerChanges() async {
    try {
      final lastSync = await lastSyncTime;
      final timestamp = lastSync?.toIso8601String();

      // Download changes since last sync
      final response = await _dioClient.get(
        '/sync/changes',
        queryParameters: timestamp != null ? {'since': timestamp} : null,
      );

      if (response.statusCode != null && response.statusCode! >= 400) {
        return false;
      }

      final body = _mapOrNull(response.data);
      if (body == null) {
        return false;
      }

      final rawChanges = body['data'] is Map<String, dynamic>
          ? Map<String, dynamic>.from(body['data'] as Map)
          : body;

      await _applyServerChanges(rawChanges);
      return true;
    } catch (e) {
      print('Error downloading server changes: $e');
      return false;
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

  Future<void> _applyServerChanges(Map<String, dynamic> changes) async {
    await _databaseService.transaction((txn) async {
      // Apply user changes
      if (changes['users'] != null) {
        for (final user in changes['users']) {
          await _applyUserChange(txn, user);
        }
      }

      // Apply conversation changes
      if (changes['conversations'] != null) {
        for (final conversation in changes['conversations']) {
          await _applyConversationChange(txn, conversation);
        }
      }

      // Apply message changes
      if (changes['messages'] != null) {
        for (final message in changes['messages']) {
          await _applyMessageChange(txn, message);
        }
      }

      // Cache clinical datasets for offline access
      if (changes['patients'] != null) {
        await _localStorage.cachePatients(jsonEncode(changes['patients']));
        for (final patient in _asList(changes['patients'])) {
          await _upsertJsonCache(txn, 'patients_cache', patient);
        }
      }

      if (changes['staff'] != null) {
        await _localStorage.cacheStaff(jsonEncode(changes['staff']));
        for (final staff in _asList(changes['staff'])) {
          await _upsertJsonCache(txn, 'staff_cache', staff);
        }
      }

      if (changes['visit_services'] != null) {
        await _localStorage.cacheVisits(jsonEncode(changes['visit_services']));
        for (final visit in _asList(changes['visit_services'])) {
          await _upsertJsonCache(txn, 'visit_services_cache', visit);
        }
      }

      if (changes['inventory_items'] != null) {
        await _localStorage.cacheInventoryItems(
          jsonEncode(changes['inventory_items']),
        );
        for (final item in _asList(changes['inventory_items'])) {
          await _upsertJsonCache(txn, 'inventory_items_cache', item);
        }
      }

      if (changes['inventory_requests'] != null) {
        await _localStorage.cacheInventoryRequests(
          jsonEncode(changes['inventory_requests']),
        );
        for (final request in _asList(changes['inventory_requests'])) {
          await _upsertJsonCache(txn, 'inventory_requests_cache', request);
        }
      }

      if (changes['marketing_campaigns'] != null) {
        await _localStorage.cacheMarketingCampaigns(
          jsonEncode(changes['marketing_campaigns']),
        );
        for (final campaign in _asList(changes['marketing_campaigns'])) {
          await _upsertJsonCache(txn, 'marketing_campaigns_cache', campaign);
        }
      }

      if (changes['marketing_leads'] != null) {
        await _localStorage.cacheMarketingLeads(
          jsonEncode(changes['marketing_leads']),
        );
        for (final lead in _asList(changes['marketing_leads'])) {
          await _upsertJsonCache(txn, 'marketing_leads_cache', lead);
        }
      }

      if (changes['notifications'] != null) {
        await _localStorage.cacheNotifications(
          jsonEncode(changes['notifications']),
        );
      }
    });
  }

  Future<void> _applyUserChange(
    dynamic txn,
    Map<String, dynamic> userData,
  ) async {
    final existingUser = await _databaseService.query(
      'users',
      where: 'id = ?',
      whereArgs: [userData['id']],
    );

    if (existingUser.isEmpty) {
      // Insert new user
      await txn.insert('users', {
        ...userData,
        'last_synced': DateTime.now().toIso8601String(),
        'sync_status': SyncStatus.synced.value,
      });
    } else {
      // Check for conflicts and update
      await _handleUserConflict(txn, existingUser.first, userData);
    }
  }

  Future<void> _applyConversationChange(
    Transaction txn,
    Map<String, dynamic> conversationData,
  ) async {
    final normalized = conversationData.map(
      (key, value) => MapEntry(key.toString(), value),
    );

    final conversationId = normalized['id'];
    if (conversationId == null) {
      return;
    }

    final hasPending = await _hasPendingOperation(
      'conversations',
      conversationId.toString(),
    );

    if (!hasPending) {
      final createdAt = normalized['created_at'] ??
          normalized['createdAt'] ??
          DateTime.now().toIso8601String();
      final updatedAt = normalized['updated_at'] ??
          normalized['updatedAt'] ??
          createdAt;
      await txn.insert(
        'conversations',
        {
          'id': conversationId,
          'title': normalized['title'],
          'is_group': _asBool(normalized['is_group'] ?? normalized['isGroup']) ? 1 : 0,
          'unread_count': _asInt(normalized['unread_count'] ?? normalized['unreadCount']),
          'created_at': createdAt,
          'updated_at': updatedAt,
          'last_activity_at': normalized['last_activity_at'] ?? normalized['lastActivityAt'],
          'is_muted': _asBool(normalized['is_muted'] ?? normalized['isMuted']) ? 1 : 0,
          'is_pinned': _asBool(normalized['is_pinned'] ?? normalized['isPinned']) ? 1 : 0,
          'last_synced': DateTime.now().toIso8601String(),
          'sync_status': SyncStatus.synced.value,
        },
        conflictAlgorithm: ConflictAlgorithm.replace,
      );
    }

    await _upsertJsonCache(txn, 'conversations_cache', normalized);
  }

  Future<void> _applyMessageChange(
    Transaction txn,
    Map<String, dynamic> messageData,
  ) async {
    final normalized = messageData.map(
      (key, value) => MapEntry(key.toString(), value),
    );

    final messageId = normalized['id'];
    final conversationId =
        normalized['conversation_id'] ?? normalized['conversationId'];
    if (messageId == null || conversationId == null) {
      return;
    }

    final createdAt = normalized['created_at'] ??
        normalized['createdAt'] ??
        DateTime.now().toIso8601String();
    final updatedAt = normalized['updated_at'] ??
        normalized['updatedAt'] ??
        createdAt;

    await txn.insert(
      'messages',
      {
        'id': messageId,
        'conversation_id': conversationId,
        'sender_id': normalized['sender_id'] ?? normalized['senderId'],
        'content': normalized['content'],
        'type': (normalized['type'] ?? 'text').toString(),
        'status': (normalized['status'] ?? 'sent').toString(),
        'created_at': createdAt,
        'updated_at': updatedAt,
        'read_at': normalized['read_at'] ?? normalized['readAt'],
        'reply_to_id': normalized['reply_to_id'] ?? normalized['replyToId'],
        'is_edited': _asBool(normalized['is_edited'] ?? normalized['isEdited']) ? 1 : 0,
        'edited_at': normalized['edited_at'] ?? normalized['editedAt'],
        'last_synced': DateTime.now().toIso8601String(),
        'sync_status': SyncStatus.synced.value,
      },
      conflictAlgorithm: ConflictAlgorithm.replace,
    );

    await _upsertJsonCache(txn, 'messages_cache', normalized);
  }

  Future<void> _handleUserConflict(
    dynamic txn,
    Map<String, dynamic> localUser,
    Map<String, dynamic> serverUser,
  ) async {
    final localUpdated = DateTime.parse(localUser['updated_at']);
    final serverUpdated = DateTime.parse(serverUser['updated_at']);

    if (serverUpdated.isAfter(localUpdated)) {
      // Server version is newer, update local
      await txn.update(
        'users',
        {
          ...serverUser,
          'last_synced': DateTime.now().toIso8601String(),
          'sync_status': SyncStatus.synced.value,
        },
        where: 'id = ?',
        whereArgs: [serverUser['id']],
      );
    } else if (localUpdated.isAfter(serverUpdated)) {
      // Local version is newer, mark for upload
      await txn.update(
        'users',
        {'sync_status': SyncStatus.pending.value},
        where: 'id = ?',
        whereArgs: [localUser['id']],
      );
    }
    // If timestamps are equal, keep server version (server wins)
  }

  Future<void> _upsertJsonCache(
    Transaction txn,
    String table,
    dynamic record,
  ) async {
    if (record is! Map) {
      return;
    }

    final normalized = record.map(
      (key, value) => MapEntry(key.toString(), value),
    );
    final dynamic rawId =
        normalized['id'] ?? normalized['uuid'] ?? normalized['code'];
    if (rawId == null) {
      return;
    }

    final cacheId = rawId.toString();
    final baseTable = _cacheTableToQueueTable(table);
    final hasPendingConflict =
        baseTable != null && await _hasPendingOperation(baseTable, cacheId);

    Map<String, dynamic>? existing;
    final existingRows = await txn.query(
      table,
      where: 'id = ?',
      whereArgs: [cacheId],
      limit: 1,
    );

    if (existingRows.isNotEmpty) {
      try {
        existing = jsonDecode(
          existingRows.first['data'] as String,
        ).cast<String, dynamic>();
      } catch (_) {
        existing = null;
      }
    }

    Map<String, dynamic> resolved = Map<String, dynamic>.from(normalized);

    if (existing != null && existing.isNotEmpty) {
      final strategy = hasPendingConflict
          ? ConflictStrategy.clientWins
          : ConflictStrategy.serverWins;
      try {
        resolved = await _conflictResolver.resolveConflict(
          existing,
          normalized.cast<String, dynamic>(),
          strategy,
        );
      } catch (_) {
        resolved = hasPendingConflict
            ? existing
            : normalized.cast<String, dynamic>();
      }
    }

    final updatedAt = resolved['updated_at'] ?? resolved['updatedAt'];

    final row = <String, dynamic>{
      'id': cacheId,
      'data': jsonEncode(resolved),
      'updated_at': (updatedAt ?? DateTime.now().toIso8601String()).toString(),
    };

    if (table == 'messages_cache') {
      final convId = resolved['conversation_id'] ?? resolved['conversationId'];
      if (convId != null) {
        row['conversation_id'] = convId.toString();
      }
    }

    await txn.insert(
      table,
      row,
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  List<dynamic> _asList(dynamic value) {
    if (value is List) {
      return value;
    }
    if (value is Iterable) {
      return value.toList();
    }
    return const [];
  }

  Future<bool> _hasPendingOperation(String tableName, String recordId) async {
    final dynamic whereId = int.tryParse(recordId) ?? recordId;
    final pending = await _databaseService.query(
      'sync_queue',
      where: 'table_name = ? AND record_id = ?',
      whereArgs: [tableName, whereId],
      limit: 1,
    );
    return pending.isNotEmpty;
  }

  String? _cacheTableToQueueTable(String table) {
    switch (table) {
      case 'patients_cache':
        return 'patients';
      case 'staff_cache':
        return 'staff';
      case 'visit_services_cache':
        return 'visit_services';
      case 'inventory_items_cache':
        return 'inventory_items';
      case 'inventory_requests_cache':
        return 'inventory_requests';
      case 'conversations_cache':
        return 'conversations';
      case 'messages_cache':
        return 'messages';
      case 'marketing_campaigns_cache':
        return null;
      case 'marketing_leads_cache':
        return null;
      default:
        return null;
    }
  }

  bool _asBool(dynamic value) {
    if (value is bool) return value;
    if (value is num) return value != 0;
    if (value is String) {
      return value == '1' || value.toLowerCase() == 'true';
    }
    return false;
  }

  int _asInt(dynamic value) {
    if (value is int) return value;
    if (value is num) return value.toInt();
    if (value is String) {
      return int.tryParse(value) ?? 0;
    }
    return 0;
  }

  Future<bool> _syncUsers() async {
    // Implementation for user sync
    return true;
  }

  Future<bool> _syncConversations() async {
    // Implementation for conversation sync
    return true;
  }

  Future<bool> _syncMessages() async {
    // Implementation for message sync
    return true;
  }

  Future<void> _cleanupSyncQueue() async {
    // Remove old failed operations (older than 7 days)
    final cutoffDate = DateTime.now().subtract(const Duration(days: 7));
    await _databaseService.delete(
      'sync_queue',
      where: 'created_at < ? AND retry_count > 3',
      whereArgs: [cutoffDate.toIso8601String()],
    );
  }

  // Queue operations for offline sync
  Future<void> queueOperation(
    String tableName,
    SyncOperation operation,
    Map<String, dynamic> data,
  ) async {
    await _databaseService.insert('sync_queue', {
      'table_name': tableName,
      'record_id': data['id'],
      'operation': operation.name,
      'data': jsonEncode(data),
      'created_at': DateTime.now().toIso8601String(),
      'retry_count': 0,
    });
  }

  void dispose() {
    _syncStatusController.close();
  }
}

class SyncResult {
  final bool success;
  final String message;
  final Map<String, bool>? details;

  SyncResult({required this.success, required this.message, this.details});
}

class SyncProgress {
  final bool isInProgress;
  final double progress;
  final String? currentOperation;

  SyncProgress({
    required this.isInProgress,
    required this.progress,
    this.currentOperation,
  });
}
