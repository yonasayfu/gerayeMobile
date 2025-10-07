import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import 'package:geraye_healthcare_mobile/core/errors/failures.dart';
import 'package:geraye_healthcare_mobile/core/sync/background_sync_service.dart';
import 'package:geraye_healthcare_mobile/core/sync/sync_service.dart';
import 'package:geraye_healthcare_mobile/core/storage/secure_storage_service.dart';
import 'package:geraye_healthcare_mobile/data/datasources/message_local_datasource.dart';
import 'package:geraye_healthcare_mobile/data/datasources/message_remote_datasource.dart';
import 'package:geraye_healthcare_mobile/data/models/message_model.dart';
import 'package:geraye_healthcare_mobile/data/repositories/message_repository_impl.dart';
import 'package:geraye_healthcare_mobile/domain/entities/message.dart';

class MockMessageRemoteDataSource extends Mock implements MessageRemoteDataSource {}

class MockMessageLocalDataSource extends Mock implements MessageLocalDataSource {}

class MockConnectivityService extends Mock implements ConnectivityService {}

class MockOfflineQueueManager extends Mock implements OfflineQueueManager {}

class MockSecureStorageService extends Mock implements SecureStorageService {}

class MockSyncService extends Mock implements SyncService {}

class MockBackgroundSyncService extends Mock implements BackgroundSyncService {}

void main() {
  setUpAll(() {
    registerFallbackValue(
      MessageModel(
        id: -1,
        conversationId: 1,
        senderId: 1,
        content: 'fallback',
        type: MessageType.text,
        status: MessageStatus.sending,
        createdAt: DateTime(2024, 1, 1),
        updatedAt: DateTime(2024, 1, 1),
      ),
    );
    registerFallbackValue(SyncOperation.create);
  });

  group('MessageRepositoryImpl - offline queue', () {
    late MessageRepositoryImpl repository;
    late MockMessageRemoteDataSource remoteDataSource;
    late MockMessageLocalDataSource localDataSource;
    late MockConnectivityService connectivityService;
    late MockOfflineQueueManager offlineQueueManager;
    late MockSecureStorageService secureStorage;

    setUp(() {
      remoteDataSource = MockMessageRemoteDataSource();
      localDataSource = MockMessageLocalDataSource();
      connectivityService = MockConnectivityService();
      offlineQueueManager = MockOfflineQueueManager();
      secureStorage = MockSecureStorageService();

      repository = MessageRepositoryImpl(
        remoteDataSource,
        localDataSource,
        connectivityService,
        offlineQueueManager,
        secureStorage,
      );
    });

    test('queues message locally when offline', () async {
      when(() => connectivityService.isConnected).thenAnswer((_) => false);
      when(() => secureStorage.getUserData()).thenAnswer(
        (_) async => '{"id": 99}',
      );
      when(() => localDataSource.insertPendingMessage(any())).thenAnswer(
        (invocation) async => invocation.positionalArguments.first as MessageModel,
      );
      when(
        () => offlineQueueManager.queueOfflineOperation(
          any(),
          any(),
          any(),
        ),
      ).thenAnswer((_) async {});

      final result = await repository.sendMessage(7, 'Offline hello');

      expect(result.isRight(), isTrue);
      result.fold(
        (failure) => fail('Expected success but got $failure'),
        (message) {
          expect(message.status, MessageStatus.sending);
          expect(message.localId, isNotEmpty);
          expect(message.id, lessThan(0));
          expect(message.senderId, 99);
          expect(message.content, 'Offline hello');
        },
      );

      final capturedPayload = verify(
        () => offlineQueueManager.queueOfflineOperation(
          'messages',
          SyncOperation.create,
          captureAny<Map<String, dynamic>>(),
        ),
      ).captured.first as Map<String, dynamic>;

      expect(capturedPayload['conversationId'], 7);
      expect(capturedPayload['content'], 'Offline hello');
      expect(capturedPayload['local_id'], isNotEmpty);

      verify(() => localDataSource.insertPendingMessage(any())).called(1);
    });

    test('returns network failure when offline cache empty', () async {
      when(() => connectivityService.isConnected).thenAnswer((_) => false);
      when(() => localDataSource.getConversations(limit: any(named: 'limit'), offset: any(named: 'offset')))
          .thenAnswer((_) async => <ConversationModel>[]);

      final either = await repository.getConversations();

      expect(either.isLeft(), isTrue);
      either.fold(
        (failure) {
          expect(failure, isA<NetworkFailure>());
        },
        (_) => fail('Expected failure when no cache available'),
      );
    });
  });

  group('OfflineQueueManager', () {
    late MockSyncService syncService;
    late MockConnectivityService connectivityService;
    late MockBackgroundSyncService backgroundSyncService;
    late StreamController<bool> connectionController;
    late OfflineQueueManager offlineQueueManager;
    var isConnected = false;

    setUp(() {
      syncService = MockSyncService();
      connectivityService = MockConnectivityService();
      backgroundSyncService = MockBackgroundSyncService();
      connectionController = StreamController<bool>.broadcast();
      isConnected = false;

      when(() => syncService.queueOperation(any(), any(), any()))
          .thenAnswer((_) async {});
      when(() => backgroundSyncService.scheduleImmediateSync())
          .thenAnswer((_) async {});
      when(() => connectivityService.connectionStatusStream)
          .thenAnswer((_) => connectionController.stream);
      when(() => connectivityService.isConnected)
          .thenAnswer((_) => isConnected);

      offlineQueueManager = OfflineQueueManager(
        syncService,
        connectivityService,
        backgroundSyncService,
      );
    });

    tearDown(() async {
      await connectionController.close();
    });

    test('queues operations and triggers sync when connectivity returns', () async {
      await offlineQueueManager.queueOfflineOperation(
        'messages',
        SyncOperation.create,
        {'content': 'test'},
      );

      verify(
        () => syncService.queueOperation(
          'messages',
          SyncOperation.create,
          any<Map<String, dynamic>>(),
        ),
      ).called(1);
      verifyNever(() => backgroundSyncService.scheduleImmediateSync());

      isConnected = true;
      connectionController.add(true);
      await Future<void>.delayed(Duration(milliseconds: 10));

      verify(() => backgroundSyncService.scheduleImmediateSync()).called(1);
    });
  });
}
