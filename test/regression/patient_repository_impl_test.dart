import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import 'package:geraye_healthcare_mobile/core/errors/exceptions.dart';
import 'package:geraye_healthcare_mobile/core/errors/failures.dart';
import 'package:geraye_healthcare_mobile/core/network/network_info.dart';
import 'package:geraye_healthcare_mobile/core/sync/background_sync_service.dart';
import 'package:geraye_healthcare_mobile/core/sync/sync_service.dart';
import 'package:geraye_healthcare_mobile/data/datasources/patient_remote_datasource.dart';
import 'package:geraye_healthcare_mobile/data/repositories/patient_repository_impl.dart';

class MockPatientRemoteDataSource extends Mock implements PatientRemoteDataSource {}

class MockNetworkInfo extends Mock implements NetworkInfo {}

class MockOfflineQueueManager extends Mock implements OfflineQueueManager {}

void main() {
  late MockPatientRemoteDataSource remoteDataSource;
  late MockNetworkInfo networkInfo;
  late MockOfflineQueueManager offlineQueueManager;
  late PatientRepositoryImpl repository;

  setUpAll(() {
    registerFallbackValue(SyncOperation.create);
  });

  setUp(() {
    remoteDataSource = MockPatientRemoteDataSource();
    networkInfo = MockNetworkInfo();
    offlineQueueManager = MockOfflineQueueManager();
    repository = PatientRepositoryImpl(
      remoteDataSource,
      networkInfo,
      offlineQueueManager,
    );
  });

  test('createPatient queues payload when offline and returns placeholder entity', () async {
    when(() => networkInfo.isConnected).thenAnswer((_) async => false);
    when(
      () => offlineQueueManager.queueOfflineOperation(
        any(),
        any(),
        any(),
      ),
    ).thenAnswer((_) async {});

    final payload = {
      'full_name': 'Offline Patient',
      'gender': 'female',
      'phone': '+251900000000',
    };

    final result = await repository.createPatient(payload);

    expect(result.isRight(), isTrue);
    result.fold(
      (_) => fail('Expected offline placeholder'),
      (patient) {
        expect(patient.id, lessThan(0));
        expect(patient.fullName, equals('Offline Patient'));
        expect(patient.status, equals('pending_sync'));
      },
    );

    final captured = verify(
      () => offlineQueueManager.queueOfflineOperation(
        'patients',
        SyncOperation.create,
        captureAny<Map<String, dynamic>>(),
      ),
    ).captured.first as Map<String, dynamic>;

    expect(captured['full_name'], equals('Offline Patient'));
    expect(captured['status'], equals('pending_sync'));
    expect(captured['id'], isA<int>());
    expect((captured['id'] as int) < 0, isTrue);
  });

  test('deletePatient queues delete operation when offline', () async {
    when(() => networkInfo.isConnected).thenAnswer((_) async => false);
    when(
      () => offlineQueueManager.queueOfflineOperation(
        any(),
        any(),
        any(),
      ),
    ).thenAnswer((_) async {});

    final result = await repository.deletePatient('42');

    expect(result.isRight(), isTrue);
    verify(
      () => offlineQueueManager.queueOfflineOperation(
        'patients',
        SyncOperation.delete,
        {'id': 42},
      ),
    ).called(1);
  });

  test('updatePatient returns server failure when remote throws', () async {
    when(() => networkInfo.isConnected).thenAnswer((_) async => true);
    when(() => remoteDataSource.updatePatient(any(), any())).thenThrow(
      ServerException(message: 'boom'),
    );

    final result = await repository.updatePatient('1', {'full_name': 'Test'});

    expect(result.isLeft(), isTrue);
    result.fold(
      (failure) {
        expect(failure, isA<ServerFailure>());
      },
      (_) => fail('Expected failure'),
    );
  });
}
