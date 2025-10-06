import 'package:dartz/dartz.dart';

import '../../core/errors/failures.dart';
import '../entities/patient.dart';

abstract class PatientRepository {
  Future<Either<Failure, List<Patient>>> getPatients();
  Future<Either<Failure, Patient>> getPatient(String id);
  Future<Either<Failure, Patient>> createPatient(Map<String, dynamic> patientData);
  Future<Either<Failure, Patient>> updatePatient(String id, Map<String, dynamic> patientData);
  Future<Either<Failure, void>> deletePatient(String id);
}
