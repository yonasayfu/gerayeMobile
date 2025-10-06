import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/di/injection.dart';
import '../../domain/repositories/patient_repository.dart';

final patientFormProvider = StateNotifierProvider<PatientFormNotifier, AsyncValue<void>>((ref) {
  final patientRepository = getIt<PatientRepository>();
  return PatientFormNotifier(patientRepository);
});

class PatientFormNotifier extends StateNotifier<AsyncValue<void>> {
  final PatientRepository _patientRepository;

  PatientFormNotifier(this._patientRepository) : super(const AsyncValue.data(null));

  Future<void> createPatient(Map<String, dynamic> patientData) async {
    state = const AsyncValue.loading();
    final result = await _patientRepository.createPatient(patientData);
    result.fold(
      (failure) => state = AsyncValue.error(failure, StackTrace.current),
      (success) => state = const AsyncValue.data(null),
    );
  }

  Future<void> updatePatient(String id, Map<String, dynamic> patientData) async {
    state = const AsyncValue.loading();
    final result = await _patientRepository.updatePatient(id, patientData);
    result.fold(
      (failure) => state = AsyncValue.error(failure, StackTrace.current),
      (success) => state = const AsyncValue.data(null),
    );
  }

  Future<void> deletePatient(String id) async {
    state = const AsyncValue.loading();
    final result = await _patientRepository.deletePatient(id);
    result.fold(
      (failure) => state = AsyncValue.error(failure, StackTrace.current),
      (success) => state = const AsyncValue.data(null),
    );
  }
}
