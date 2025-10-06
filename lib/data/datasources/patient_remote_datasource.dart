import 'package:injectable/injectable.dart';

import '../../core/constants/api_endpoints.dart';
import '../../core/errors/exceptions.dart';
import '../../core/network/dio_client.dart';
import '../models/patient_model.dart';

abstract class PatientRemoteDataSource {
  Future<List<PatientModel>> getPatients();
  Future<PatientModel> getPatient(String id);
  Future<PatientModel> createPatient(Map<String, dynamic> patientData);
  Future<PatientModel> updatePatient(
    String id,
    Map<String, dynamic> patientData,
  );
  Future<void> deletePatient(String id);
}

@LazySingleton(as: PatientRemoteDataSource)
class PatientRemoteDataSourceImpl implements PatientRemoteDataSource {
  final DioClient _dioClient;

  PatientRemoteDataSourceImpl(this._dioClient);

  @override
  Future<List<PatientModel>> getPatients() async {
    try {
      final response = await _dioClient.get(ApiEndpoints.patients);
      final payload = _map(response.data);
      final dataSection = _map(payload['data']);
      final patients = dataSection['patients'] ?? dataSection['data'] ?? [];
      if (patients is List) {
        return patients
            .whereType<Map>()
            .map((patient) => PatientModel.fromJson(_map(patient)))
            .toList();
      }
      return const [];
    } catch (e) {
      throw ServerException(message: e.toString());
    }
  }

  @override
  Future<PatientModel> getPatient(String id) async {
    try {
      final response = await _dioClient.get('${ApiEndpoints.patients}/$id');
      final payload = _map(response.data);
      final dataSection = _map(payload['data']);
      final patientJson = _map(dataSection['patient'] ?? dataSection);
      if (patientJson.isEmpty) {
        throw ServerException(message: 'Patient payload is empty');
      }
      return PatientModel.fromJson(patientJson);
    } catch (e) {
      throw ServerException(message: e.toString());
    }
  }

  @override
  Future<PatientModel> createPatient(Map<String, dynamic> patientData) async {
    try {
      final response = await _dioClient.post(
        ApiEndpoints.patients,
        data: patientData,
      );
      final payload = _map(response.data);
      final dataSection = _map(payload['data']);
      final patientJson = _map(dataSection['patient'] ?? dataSection);
      if (patientJson.isEmpty) {
        throw ServerException(message: 'Patient payload is empty');
      }
      return PatientModel.fromJson(patientJson);
    } catch (e) {
      throw ServerException(message: e.toString());
    }
  }

  @override
  Future<PatientModel> updatePatient(
    String id,
    Map<String, dynamic> patientData,
  ) async {
    try {
      final response = await _dioClient.patch(
        '${ApiEndpoints.patients}/$id',
        data: patientData,
      );
      final payload = _map(response.data);
      final dataSection = _map(payload['data']);
      final patientJson = _map(dataSection['patient'] ?? dataSection);
      if (patientJson.isEmpty) {
        throw ServerException(message: 'Patient payload is empty');
      }
      return PatientModel.fromJson(patientJson);
    } catch (e) {
      throw ServerException(message: e.toString());
    }
  }

  @override
  Future<void> deletePatient(String id) async {
    try {
      await _dioClient.delete('${ApiEndpoints.patients}/$id');
    } catch (e) {
      throw ServerException(message: e.toString());
    }
  }

  Map<String, dynamic> _map(dynamic value) {
    if (value is Map<String, dynamic>) return value;
    if (value is Map) {
      return value.map((key, value) => MapEntry(key.toString(), value));
    }
    return {};
  }
}
