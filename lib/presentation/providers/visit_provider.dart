import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/access/mobile_access_control.dart';
import '../../core/di/injection.dart';
import '../../data/models/visit_service_model.dart';
import '../../data/repositories/healthcare_repository.dart';
import 'auth_provider.dart';
import 'patient_provider.dart';
import 'persona_provider.dart';

enum VisitTab { today, scheduled, inProgress, completed }

class VisitFilters {
  final String serviceType;
  final String priority;
  final String? startDate;
  final String? endDate;

  const VisitFilters({
    this.serviceType = 'all',
    this.priority = 'all',
    this.startDate,
    this.endDate,
  });

  VisitFilters copyWith({
    String? serviceType,
    String? priority,
    String? startDate,
    String? endDate,
  }) {
    return VisitFilters(
      serviceType: serviceType ?? this.serviceType,
      priority: priority ?? this.priority,
      startDate: startDate ?? this.startDate,
      endDate: endDate ?? this.endDate,
    );
  }

  bool get hasFilters =>
      serviceType != 'all' || priority != 'all' || startDate != null || endDate != null;
}

final visitFiltersProvider = StateProvider<VisitFilters>((ref) => const VisitFilters());

final visitListProvider = FutureProvider.family.autoDispose<List<VisitServiceModel>, VisitTab>((ref, tab) async {
  final repository = getIt<HealthcareRepository>();
  final persona = ref.watch(mobilePersonaProvider);
  final authState = ref.watch(authProvider);
  final user = authState.user;
  final filters = ref.watch(visitFiltersProvider);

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
      status = 'Scheduled';
      break;
    case VisitTab.inProgress:
      status = 'In Progress';
      break;
    case VisitTab.completed:
      status = 'Completed';
      break;
  }

  if (filters.startDate != null) {
    startDate = filters.startDate;
  }

  if (filters.endDate != null) {
    endDate = filters.endDate;
  }

  final result = await repository.getVisitServices(
    page: 1,
    perPage: 50,
    patientId: patientId,
    staffId: staffId,
    status: status,
    serviceType: filters.serviceType == 'all' ? null : filters.serviceType,
    priority: filters.priority == 'all' ? null : filters.priority,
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
