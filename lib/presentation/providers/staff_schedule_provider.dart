import 'package:equatable/equatable.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../core/di/injection.dart';
import '../../core/error/failures.dart';
import '../../data/models/visit_service_model.dart';
import '../../data/repositories/healthcare_repository.dart';

class StaffScheduleRequest extends Equatable {
  const StaffScheduleRequest({
    required this.staffId,
    required this.start,
    required this.end,
  });

  final int staffId;
  final DateTime start;
  final DateTime end;

  @override
  List<Object?> get props => [staffId, start, end];
}

class StaffScheduleState {
  const StaffScheduleState({
    this.eventsByDay = const {},
    this.isLoading = false,
    this.error,
  });

  final Map<DateTime, List<VisitServiceModel>> eventsByDay;
  final bool isLoading;
  final String? error;

  StaffScheduleState copyWith({
    Map<DateTime, List<VisitServiceModel>>? eventsByDay,
    bool? isLoading,
    String? error,
    bool clearError = false,
  }) {
    return StaffScheduleState(
      eventsByDay: eventsByDay ?? this.eventsByDay,
      isLoading: isLoading ?? this.isLoading,
      error: clearError ? null : (error ?? this.error),
    );
  }
}

class StaffScheduleNotifier extends StateNotifier<StaffScheduleState> {
  StaffScheduleNotifier(this._repository, this.request)
      : super(const StaffScheduleState()) {
    _load();
  }

  final HealthcareRepository _repository;
  final StaffScheduleRequest request;

  Future<void> reload() async => _load();

  Future<void> _load() async {
    state = state.copyWith(isLoading: true, clearError: true);

    final result = await _repository.getStaffSchedule(
      request.staffId,
      DateFormat('yyyy-MM-dd').format(request.start),
      DateFormat('yyyy-MM-dd').format(request.end),
    );

    result.fold(
      (failure) => state = state.copyWith(
        isLoading: false,
        error: failure.message ?? 'Unable to load schedule',
      ),
      (visits) {
        final grouped = <DateTime, List<VisitServiceModel>>{};
        for (final visit in visits) {
          final visitDateTime = visit.visitDateTime ?? _parseVisitDateTime(visit);
          if (visitDateTime == null) {
            continue;
          }
          final local = visitDateTime.toLocal();
          final dayKey = DateTime(local.year, local.month, local.day);
          grouped.putIfAbsent(dayKey, () => []).add(visit);
        }

        // Ensure lists are sorted by start time
        for (final entry in grouped.entries) {
          entry.value.sort((a, b) {
            final aStart = (a.visitDateTime ?? _parseVisitDateTime(a))?.toLocal() ?? DateTime.now();
            final bStart = (b.visitDateTime ?? _parseVisitDateTime(b))?.toLocal() ?? DateTime.now();
            return aStart.compareTo(bStart);
          });
        }

        state = state.copyWith(
          eventsByDay: grouped,
          isLoading: false,
          clearError: true,
        );
      },
    );
  }

  static DateTime? _parseVisitDateTime(VisitServiceModel visit) {
    try {
      final date = visit.visitDate;
      final start = visit.scheduledStartTime ?? visit.actualStartTime ?? '00:00:00';
      return DateTime.parse('${date}T$start');
    } catch (_) {
      return null;
    }
  }
}

final staffScheduleProvider = StateNotifierProvider.autoDispose
    .family<StaffScheduleNotifier, StaffScheduleState, StaffScheduleRequest>((
  ref,
  request,
) {
  final repository = getIt<HealthcareRepository>();
  return StaffScheduleNotifier(repository, request);
});
