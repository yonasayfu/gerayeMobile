import 'package:dartz/dartz.dart';
import 'package:injectable/injectable.dart';

import '../../core/errors/exceptions.dart';
import '../../core/errors/failures.dart';
import '../../core/network/network_info.dart';
import '../../core/sync/background_sync_service.dart';
import '../../core/sync/sync_service.dart';
import '../../domain/entities/patient.dart';
import '../../domain/repositories/patient_repository.dart';
import '../datasources/patient_remote_datasource.dart';
import '../models/patient_model.dart';

@LazySingleton(as: PatientRepository)
class PatientRepositoryImpl implements PatientRepository {
  final PatientRemoteDataSource _remoteDataSource;
  final NetworkInfo _networkInfo;
  final OfflineQueueManager _offlineQueueManager;

  PatientRepositoryImpl(
    this._remoteDataSource,
    this._networkInfo,
    this._offlineQueueManager,
  );

  @override
  Future<Either<Failure, List<Patient>>> getPatients() async {
    try {
      final patients = await _remoteDataSource.getPatients();
      return Right(patients.map((e) => e.toEntity()).toList());
    } on ServerException catch (e) {
      return Left(ServerFailure(message: e.message));
    }
  }

  @override
  Future<Either<Failure, Patient>> getPatient(String id) async {
    try {
      final patient = await _remoteDataSource.getPatient(id);
      return Right(patient.toEntity());
    } on ServerException catch (e) {
      return Left(ServerFailure(message: e.message));
    }
  }

  @override
  Future<Either<Failure, Patient>> createPatient(Map<String, dynamic> patientData) async {
    if (await _networkInfo.isConnected) {
      try {
        final patient = await _remoteDataSource.createPatient(patientData);
        return Right(patient.toEntity());
      } on ServerException catch (e) {
        return Left(ServerFailure(message: e.message));
      }
    }

    final queued = await _queuePatientCreate(patientData);
    return Right(queued.toEntity());
  }

  @override
  Future<Either<Failure, Patient>> updatePatient(String id, Map<String, dynamic> patientData) async {
    if (await _networkInfo.isConnected) {
      try {
        final patient = await _remoteDataSource.updatePatient(id, patientData);
        return Right(patient.toEntity());
      } on ServerException catch (e) {
        return Left(ServerFailure(message: e.message));
      }
    }

    final queued = await _queuePatientUpdate(int.parse(id), patientData);
    return Right(queued.toEntity());
  }

  @override
  Future<Either<Failure, void>> deletePatient(String id) async {
    if (await _networkInfo.isConnected) {
      try {
        await _remoteDataSource.deletePatient(id);
        return const Right(null);
      } on ServerException catch (e) {
        return Left(ServerFailure(message: e.message));
      }
    }

    await _offlineQueueManager.queueOfflineOperation(
      'patients',
      SyncOperation.delete,
      {'id': int.parse(id)},
    );

    return const Right(null);
  }

  Future<PatientModel> _queuePatientCreate(Map<String, dynamic> patientData) async {
    final tempId = -DateTime.now().millisecondsSinceEpoch;
    final payload = _normalizePatientPayload(patientData, id: tempId);

    await _offlineQueueManager.queueOfflineOperation(
      'patients',
      SyncOperation.create,
      payload,
    );

    return PatientModel.fromJson(payload);
  }

  Future<PatientModel> _queuePatientUpdate(
    int id,
    Map<String, dynamic> patientData,
  ) async {
    final payload = _normalizePatientPayload(patientData, id: id);

    await _offlineQueueManager.queueOfflineOperation(
      'patients',
      SyncOperation.update,
      payload,
    );

    return PatientModel.fromJson(payload);
  }

  Map<String, dynamic> _normalizePatientPayload(
    Map<String, dynamic> source, {
    required int id,
  }) {
    final nowIso = DateTime.now().toIso8601String();
    final payload = <String, dynamic>{...source};
    final fullName = (payload['full_name'] ?? payload['fullName'] ?? '').toString().trim();

    payload
      ..['id'] = id
      ..['full_name'] = fullName.isEmpty ? 'Unnamed Patient' : fullName
      ..['status'] = (payload['status'] ?? 'pending_sync').toString()
      ..['created_at'] = payload['created_at'] ?? nowIso
      ..['updated_at'] = nowIso;

    if (payload['height'] is int) {
      payload['height'] = (payload['height'] as int).toDouble();
    }
    if (payload['weight'] is int) {
      payload['weight'] = (payload['weight'] as int).toDouble();
    }
    if (payload['acquisition_cost'] is int) {
      payload['acquisition_cost'] = (payload['acquisition_cost'] as int).toDouble();
    }

    return payload;
  }
}
