import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import 'package:geraye_healthcare_mobile/core/error/failures.dart';
import 'package:geraye_healthcare_mobile/core/network/network_info.dart';
import 'package:geraye_healthcare_mobile/core/sync/background_sync_service.dart';
import 'package:geraye_healthcare_mobile/core/storage/local_storage_service.dart';
import 'package:geraye_healthcare_mobile/data/datasources/healthcare_api_service.dart';
import 'package:geraye_healthcare_mobile/data/models/api_response_model.dart';
import 'package:geraye_healthcare_mobile/data/models/visit_service_model.dart';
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

  const visitModel = VisitServiceModel(
    id: 10,
    patientId: 5,
    assignedStaffId: 2,
    serviceId: 3,
    visitDate: '2025-10-08',
    scheduledStartTime: '09:00:00',
    scheduledEndTime: '09:45:00',
    actualStartTime: null,
    actualEndTime: null,
    actualDuration: null,
    serviceType: 'home_visit',
    status: 'scheduled',
    priority: 'high',
    visitLocation: 'Addis Ababa',
    patientLocation: null,
    gpsCoordinates: null,
    checkInTime: null,
    checkOutTime: null,
    checkInLocation: null,
    checkOutLocation: null,
    serviceNotes: null,
    patientCondition: null,
    treatmentProvided: null,
    medicationsAdministered: null,
    followUpRequired: false,
    followUpDate: null,
    followUpNotes: null,
    totalCost: 250.0,
    paidAmount: 0.0,
    paymentStatus: 'pending',
    paymentMethod: null,
    insuranceClaimId: null,
    rating: null,
    feedback: null,
    cancellationReason: null,
    cancelledAt: null,
    cancelledBy: null,
    createdAt: '2025-10-01T12:00:00Z',
    updatedAt: '2025-10-01T12:00:00Z',
    patient: null,
    assignedStaff: null,
    service: null,
    insuranceClaim: null,
  );

  setUp(() {
    apiService = MockHealthcareApiService();
    networkInfo = MockNetworkInfo();
    offlineQueueManager = MockOfflineQueueManager();
    localStorage = MockLocalStorageService();
    when(() => localStorage.cacheVisits(any<String>())).thenAnswer((_) async {});
    when(() => localStorage.getCachedVisits()).thenReturn(null);
    repository = HealthcareRepositoryImpl(apiService, networkInfo, offlineQueueManager, localStorage);
  });

  test('checkInVisit returns visit details when API call succeeds', () async {
    when(() => networkInfo.isConnected).thenAnswer((_) async => true);
    when(() => apiService.checkInVisit(any(), any())).thenAnswer(
      (_) async => ApiResponse.success(data: visitModel),
    );

    final result = await repository.checkInVisit(10, {'latitude': 9.03});

    expect(result.isRight(), isTrue);
    result.fold(
      (_) => fail('Expected success'),
      (visit) {
        expect(visit.id, equals(10));
        expect(visit.status, equals('scheduled'));
      },
    );

    verify(() => apiService.checkInVisit(10, {'latitude': 9.03})).called(1);
  });

  test('checkInVisit surfaces NetworkFailure when offline', () async {
    when(() => networkInfo.isConnected).thenAnswer((_) async => false);

    final result = await repository.checkInVisit(11, {'latitude': 0});

    expect(result.isLeft(), isTrue);
    result.fold(
      (failure) => expect(failure, isA<NetworkFailure>()),
      (_) => fail('Expected network failure'),
    );

    verifyNever(() => apiService.checkInVisit(any(), any()));
  });
}
