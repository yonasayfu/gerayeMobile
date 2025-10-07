import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import 'package:geraye_healthcare_mobile/core/errors/exceptions.dart';
import 'package:geraye_healthcare_mobile/core/errors/failures.dart';
import 'package:geraye_healthcare_mobile/core/storage/secure_storage_service.dart';
import 'package:geraye_healthcare_mobile/data/datasources/auth_remote_datasource.dart';
import 'package:geraye_healthcare_mobile/data/models/user_model.dart';
import 'package:geraye_healthcare_mobile/data/repositories/auth_repository_impl.dart';

class MockAuthRemoteDataSource extends Mock implements AuthRemoteDataSource {}

class MockSecureStorageService extends Mock implements SecureStorageService {}

void main() {
  late MockAuthRemoteDataSource remoteDataSource;
  late MockSecureStorageService secureStorage;
  late AuthRepositoryImpl repository;

  final sampleUser = UserModel(
    id: 1,
    name: 'Dr. Ada Lovelace',
    email: 'ada@example.com',
    createdAt: DateTime(2025, 1, 1),
    updatedAt: DateTime(2025, 1, 1, 12),
    roles: const ['clinician'],
    permissions: const ['patients.create'],
    modules: const [],
  );

  setUpAll(() {
    registerFallbackValue(
      LoginRequest(email: 'fallback@example.com', password: 'secret'),
    );
    registerFallbackValue(
      RegisterRequest(
        name: 'Fallback',
        email: 'fallback@example.com',
        password: 'secret',
        passwordConfirmation: 'secret',
      ),
    );
  });

  setUp(() {
    remoteDataSource = MockAuthRemoteDataSource();
    secureStorage = MockSecureStorageService();
    repository = AuthRepositoryImpl(remoteDataSource, secureStorage);
  });

  group('login', () {
    test('stores credentials and returns user when remote login succeeds', () async {
      final response = AuthResponse(
        accessToken: 'token-123',
        refreshToken: 'refresh-abc',
        user: sampleUser,
      );

      when(() => remoteDataSource.login(any())).thenAnswer((_) async => response);
      when(() => secureStorage.saveToken(any())).thenAnswer((_) async {});
      when(() => secureStorage.saveRefreshToken(any())).thenAnswer((_) async {});
      when(() => secureStorage.saveUserData(any())).thenAnswer((_) async {});

      final result = await repository.login('ada@example.com', 'hunter2');

      expect(result.isRight(), isTrue);
      result.fold(
        (_) => fail('Expected login to succeed'),
        (user) {
          expect(user.id, equals(1));
          expect(user.email, equals('ada@example.com'));
        },
      );

      verify(() => remoteDataSource.login(any())).called(1);
      verify(() => secureStorage.saveToken('token-123')).called(1);
      verify(() => secureStorage.saveRefreshToken('refresh-abc')).called(1);
      final capturedPayloads = verify(
        () => secureStorage.saveUserData(captureAny()),
      ).captured;
      expect(capturedPayloads, hasLength(1));
      final savedJson = jsonDecode(capturedPayloads.first as String) as Map<String, dynamic>;
      expect(savedJson['email'], equals('ada@example.com'));
    });

    test('maps validation errors from remote into ValidationFailure', () async {
      when(() => remoteDataSource.login(any())).thenThrow(
        ValidationException(
          message: 'Invalid credentials',
          errors: {'email': ['These details do not match our records.']},
        ),
      );

      final result = await repository.login('invalid@example.com', 'wrong');

      expect(result.isLeft(), isTrue);
      result.fold(
        (failure) {
          expect(failure, isA<ValidationFailure>());
          expect(failure.message, equals('Invalid credentials'));
        },
        (_) => fail('Expected validation failure'),
      );

      verifyNever(() => secureStorage.saveToken(any()));
      verifyNever(() => secureStorage.saveUserData(any()));
    });
  });
}
