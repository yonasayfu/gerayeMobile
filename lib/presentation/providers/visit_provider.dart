import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/access/mobile_access_control.dart';
import '../../core/di/injection.dart';
import '../../data/models/visit_service_model.dart';
import '../../data/repositories/healthcare_repository.dart';
import 'auth_provider.dart';
import 'patient_provider.dart';
import 'persona_provider.dart';

enum VisitTab { today, scheduled, inProgress, completed }

final visitListProvider = FutureProvider.family.autoDispose<List<VisitServiceModel>, VisitTab>((ref, tab) async {
  final repository = getIt<HealthcareRepository>();
  final persona = ref.watch(mobilePersonaProvider);
  final authState = ref.watch(authProvider);
  final user = authState.user;

  int? staffId;
  int? patientId;

  if (persona == MobilePersona.doctor || persona == MobilePersona.nurse) {
    staffId = user?.staff?.id;
  }

  if (persona == MobilePersona.patient) {
    final patientProfile = await ref.watch(patientProfileProvider.future);
    patientId = patientProfile?.id;
  }

  String? status;
  String? startDate;
  String? endDate;

  switch (tab) {
    case VisitTab.today:
      final today = DateTime.now().toIso8601String().split('T').first;
      startDate = today;
      endDate = today;
      break;
    case VisitTab.scheduled:
      status = 'scheduled';
      break;
    case VisitTab.inProgress:
      status = 'in_progress';
      break;
    case VisitTab.completed:
      status = 'completed';
      break;
  }

  final result = await repository.getVisitServices(
    page: 1,
    perPage: 50,
    patientId: patientId,
    staffId: staffId,
    status: status,
    startDate: startDate,
    endDate: endDate,
  );

  return result.fold(
    (failure) => throw Exception(failure.message ?? 'Unable to load visits'),
    (pagination) => pagination.data,
  );
});

final visitDetailProvider = FutureProvider.family.autoDispose<VisitServiceModel, String>((ref, id) async {
  final repository = getIt<HealthcareRepository>();
  final visitId = int.tryParse(id);
  if (visitId == null) {
    throw Exception('Invalid visit id');
  }

  final result = await repository.getVisitService(visitId);
  return result.fold<VisitServiceModel>(
    (failure) => throw Exception(failure.message ?? 'Unable to load visit'),
    (visit) => visit,
  );
});
