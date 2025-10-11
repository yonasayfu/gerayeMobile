import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import 'package:geraye_healthcare_mobile/core/error/failures.dart';
import 'package:geraye_healthcare_mobile/core/network/network_info.dart';
import 'package:geraye_healthcare_mobile/core/sync/background_sync_service.dart';
import 'package:geraye_healthcare_mobile/core/storage/local_storage_service.dart';
import 'package:geraye_healthcare_mobile/data/datasources/healthcare_api_service.dart';
import 'package:geraye_healthcare_mobile/data/models/api_response_model.dart';
import 'package:geraye_healthcare_mobile/data/models/pagination_model.dart';
import 'package:geraye_healthcare_mobile/data/repositories/healthcare_repository.dart';

class MockHealthcareApiService extends Mock implements HealthcareApiService {}

class MockNetworkInfo extends Mock implements NetworkInfo {}

class MockOfflineQueueManager extends Mock implements OfflineQueueManager {}

class MockLocalStorageService extends Mock implements LocalStorageService {}

void main() {
  setUpAll(() {
    registerFallbackValue(<String, dynamic>{});
  });

  late MockHealthcareApiService apiService;
  late MockNetworkInfo networkInfo;
  late MockOfflineQueueManager offlineQueueManager;
  late MockLocalStorageService localStorage;
  late HealthcareRepositoryImpl repository;

  setUp(() {
    apiService = MockHealthcareApiService();
    networkInfo = MockNetworkInfo();
    offlineQueueManager = MockOfflineQueueManager();
    localStorage = MockLocalStorageService();
    when(() => localStorage.cacheNotifications(any<String>())).thenAnswer((_) async {});
    when(() => localStorage.getCachedNotifications()).thenReturn(null);
    repository = HealthcareRepositoryImpl(apiService, networkInfo, offlineQueueManager, localStorage);
  });

  test('getNotifications returns pagination with unread count', () async {
    when(() => networkInfo.isConnected).thenAnswer((_) async => true);

    final pagination = PaginationModel<dynamic>(
      currentPage: 1,
      lastPage: 1,
      perPage: 20,
      total: 1,
      hasMore: false,
      data: const [
        {
          'id': 101,
          'type': 'visit.update',
          'title': 'Visit updated',
          'body': 'The assigned nurse has changed',
          'data': {'visit_id': 88},
          'created_at': '2025-10-01T08:30:00Z',
          'read_at': null,
        }
      ],
    );

    when(
      () => apiService.getNotifications(
        page: any(named: 'page'),
        perPage: any(named: 'perPage'),
        unreadOnly: any(named: 'unreadOnly'),
      ),
    ).thenAnswer((_) async => ApiResponse<PaginationModel<dynamic>>.success(data: pagination));

    final result = await repository.getNotifications(page: 1, perPage: 20);

    expect(result.isRight(), isTrue);
    result.fold(
      (_) => fail('Expected notifications to load'),
      (page) {
        expect(page.total, equals(1));
        expect(page.data.first.id, equals(101));
        expect(page.data.first.isRead, isFalse);
        expect(page.data.first.data['visit_id'], equals(88));
      },
    );
  });

  test('getNotifications returns NetworkFailure when offline', () async {
    when(() => networkInfo.isConnected).thenAnswer((_) async => false);

    final result = await repository.getNotifications();

    expect(result.isLeft(), isTrue);
    result.fold(
      (failure) => expect(failure, isA<NetworkFailure>()),
      (_) => fail('Expected network failure'),
    );
  });
}
