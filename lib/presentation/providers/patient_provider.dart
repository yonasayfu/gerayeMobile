import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/constants/app_constants.dart';
import '../../core/di/injection.dart';
import '../../core/error/failures.dart';
import '../../core/network/dio_client.dart';
import '../../core/storage/local_storage_service.dart';
import '../../data/models/pagination_model.dart';
import '../../data/models/patient_model.dart';
import '../../data/models/visit_service_model.dart';
import '../../data/repositories/healthcare_repository.dart';
import 'persona_provider.dart';

final patientProfileProvider = FutureProvider.autoDispose<PatientModel?>((
  ref,
) async {
  final persona = ref.watch(mobilePersonaProvider);
  if (persona != MobilePersona.patient) {
    return null;
  }

  final dioClient = getIt<DioClient>();

  try {
    final response = await dioClient.get('/patients/me');
    if (response.statusCode != null && response.statusCode! >= 400) {
      return null;
    }

    final body = _mapOrNull(response.data);
    if (body == null) {
      return null;
    }

    final data = body['data'] is Map<String, dynamic>
        ? Map<String, dynamic>.from(body['data'] as Map)
        : body;

    return PatientModel.fromJson(data);
  } catch (e) {
    return null;
  }
});

Map<String, dynamic>? _mapOrNull(dynamic value) {
  if (value is Map<String, dynamic>) {
    return value;
  }
  if (value is Map) {
    return value.map((key, value) => MapEntry(key.toString(), value));
  }
  return null;
}

class PatientListState {
  final List<PatientModel> patients;
  final bool isLoading;
  final bool isRefreshing;
  final bool isLoadingMore;
  final String? error;
  final bool hasMore;
  final int nextPage;
  final String? searchQuery;
  final String status;
  final String sortBy;
  final String sortOrder;
  final int totalCount;

  const PatientListState({
    this.patients = const [],
    this.isLoading = false,
    this.isRefreshing = false,
    this.isLoadingMore = false,
    this.error,
    this.hasMore = true,
    this.nextPage = 1,
    this.searchQuery,
    this.status = 'all',
    this.sortBy = 'name',
    this.sortOrder = 'asc',
    this.totalCount = 0,
  });

  bool get isInitialLoad => isLoading && patients.isEmpty;
  bool get showEmpty => !isLoading && patients.isEmpty && error == null;

  PatientListState copyWith({
    List<PatientModel>? patients,
    bool? isLoading,
    bool? isRefreshing,
    bool? isLoadingMore,
    String? error,
    bool clearError = false,
    bool? hasMore,
    int? nextPage,
    String? searchQuery,
    String? status,
    String? sortBy,
    String? sortOrder,
    int? totalCount,
  }) {
    return PatientListState(
      patients: patients ?? this.patients,
      isLoading: isLoading ?? this.isLoading,
      isRefreshing: isRefreshing ?? this.isRefreshing,
      isLoadingMore: isLoadingMore ?? this.isLoadingMore,
      error: clearError ? null : (error ?? this.error),
      hasMore: hasMore ?? this.hasMore,
      nextPage: nextPage ?? this.nextPage,
      searchQuery: searchQuery ?? this.searchQuery,
      status: status ?? this.status,
      sortBy: sortBy ?? this.sortBy,
      sortOrder: sortOrder ?? this.sortOrder,
      totalCount: totalCount ?? this.totalCount,
    );
  }
}

class PatientListNotifier extends StateNotifier<PatientListState> {
  PatientListNotifier(this._repository) : super(const PatientListState());

  final HealthcareRepository _repository;
  bool _isFetching = false;
  bool _cacheHydrated = false;

  static const _defaultPageSize = AppConstants.defaultPageSize;

  Future<void> loadPatients({bool refresh = false}) async {
    if (_isFetching) {
      if (!refresh) {
        return;
      }
    }

    if (!refresh && !state.hasMore) {
      return;
    }

    final bool hasExistingPatients = state.patients.isNotEmpty;
    final nextPage = refresh ? 1 : state.nextPage;

    if (!_cacheHydrated && !refresh && !hasExistingPatients) {
      await _hydrateFromCache();
    }

    if (refresh) {
      state = state.copyWith(
        isLoading: !hasExistingPatients,
        isRefreshing: hasExistingPatients,
        isLoadingMore: false,
        clearError: true,
        hasMore: true,
        nextPage: 1,
      );
    } else if (!hasExistingPatients) {
      state = state.copyWith(isLoading: true, clearError: true);
    } else {
      state = state.copyWith(isLoadingMore: true, clearError: true);
    }

    _isFetching = true;

    try {
      final result = await _repository.getPatients(
        page: nextPage,
        perPage: _defaultPageSize,
        search: state.searchQuery?.isNotEmpty == true
            ? state.searchQuery
            : null,
        status: _statusFilterValue(state.status),
        sortBy: _mapSortField(state.sortBy),
        sortOrder: state.sortOrder,
      );

      final localStorage = getIt<LocalStorageService>();

      await result.fold<Future<void>>(
        (failure) async {
          if (failure is NetworkFailure) {
            final cached = localStorage.getCachedPatients();
            if (cached != null) {
              try {
                final decoded = jsonDecode(cached);
                if (decoded is List) {
                  final patients = decoded
                      .whereType<Map<String, dynamic>>()
                      .map(PatientModel.fromJson)
                      .toList();

                  state = state.copyWith(
                    patients: patients,
                    isLoading: false,
                    isRefreshing: false,
                    isLoadingMore: false,
                    hasMore: false,
                    nextPage: 1,
                    totalCount: patients.length,
                    clearError: true,
                  );
                  return;
                }
              } catch (_) {
                // fall through to default failure handling
              }
            }
          }

          _handleFailure(failure, refresh: refresh);
        },
        (pagination) async {
          _handleSuccess(pagination, refresh: refresh);
          try {
            final payload = jsonEncode(
              pagination.data.map((patient) => patient.toJson()).toList(),
            );
            await localStorage.cachePatients(payload);
          } catch (_) {
            // Ignore cache errors to avoid blocking UI updates
          }
        },
      );
    } catch (error) {
      _handleFailure(UnknownFailure(error.toString()), refresh: refresh);
    } finally {
      _isFetching = false;
    }
  }

  Future<void> _hydrateFromCache() async {
    final localStorage = getIt<LocalStorageService>();
    final cached = localStorage.getCachedPatients();
    if (cached == null) {
      _cacheHydrated = true;
      return;
    }

    try {
      final decoded = jsonDecode(cached);
      if (decoded is List) {
        final patients = decoded
            .whereType<Map<String, dynamic>>()
            .map(PatientModel.fromJson)
            .toList();

        if (patients.isNotEmpty) {
          state = state.copyWith(
            patients: patients,
            isLoading: false,
            isRefreshing: false,
            hasMore: false,
            nextPage: 1,
            totalCount: patients.length,
            clearError: true,
          );
        }
      }
    } catch (_) {
      // Ignore cache parse issues
    } finally {
      _cacheHydrated = true;
    }
  }

  Future<void> refresh() => loadPatients(refresh: true);

  Future<void> loadMore() => loadPatients();

  void updateSearch(String query) {
    final trimmed = query.trim();
    final normalized = trimmed.isEmpty ? null : trimmed;
    if (normalized == state.searchQuery) {
      return;
    }
    state = state.copyWith(searchQuery: normalized, nextPage: 1, hasMore: true);
    loadPatients(refresh: true);
  }

  void updateStatus(String status) {
    if (status == state.status) {
      return;
    }
    state = state.copyWith(status: status, nextPage: 1, hasMore: true);
    loadPatients(refresh: true);
  }

  void updateSort({String? sortBy, String? sortOrder}) {
    final newSortBy = sortBy ?? state.sortBy;
    final newSortOrder = sortOrder ?? state.sortOrder;
    if (newSortBy == state.sortBy && newSortOrder == state.sortOrder) {
      return;
    }
    state = state.copyWith(
      sortBy: newSortBy,
      sortOrder: newSortOrder,
      nextPage: 1,
      hasMore: true,
    );
    loadPatients(refresh: true);
  }

  void clearError() {
    if (state.error != null) {
      state = state.copyWith(clearError: true);
    }
  }

  void _handleFailure(Failure failure, {required bool refresh}) {
    state = state.copyWith(
      isLoading: false,
      isRefreshing: false,
      isLoadingMore: false,
      error: failure.message,
      nextPage: refresh ? 1 : state.nextPage,
    );
  }

  void _handleSuccess(
    PaginationModel<PatientModel> pagination, {
    required bool refresh,
  }) {
    final data = pagination.data;
    final combined = refresh ? data : [...state.patients, ...data];
    final hasMore = pagination.hasMore;
    final nextPage = hasMore
        ? pagination.currentPage + 1
        : pagination.currentPage;

    state = state.copyWith(
      patients: combined,
      isLoading: false,
      isRefreshing: false,
      isLoadingMore: false,
      hasMore: hasMore,
      nextPage: nextPage,
      totalCount: pagination.total,
      clearError: true,
    );
  }

  String? _statusFilterValue(String status) {
    if (status == 'all') {
      return null;
    }
    return status;
  }

  String? _mapSortField(String sortBy) {
    switch (sortBy) {
      case 'name':
        return 'full_name';
      case 'created_at':
        return 'created_at';
      case 'last_visit':
        return 'last_visit_date';
      case 'age':
        return 'date_of_birth';
      default:
        return null;
    }
  }
}

final patientListProvider =
    StateNotifierProvider.autoDispose<PatientListNotifier, PatientListState>((
      ref,
    ) {
      final repository = getIt<HealthcareRepository>();
      final notifier = PatientListNotifier(repository);
      return notifier;
    });

final patientDetailProvider = FutureProvider.autoDispose
    .family<PatientModel, String>((ref, id) async {
      final repository = getIt<HealthcareRepository>();
      final parsedId = int.tryParse(id);
      if (parsedId == null) {
        throw Exception('Invalid patient id: $id');
      }

      final result = await repository.getPatient(parsedId);
      return result.fold(
        (failure) => throw Exception(failure.message),
        (patient) => patient,
      );
    });

final patientVisitsProvider = FutureProvider.autoDispose
    .family<List<VisitServiceModel>, int>((ref, patientId) async {
      final repository = getIt<HealthcareRepository>();
      final result = await repository.getVisitServices(
        page: 1,
        perPage: AppConstants.defaultPageSize,
        patientId: patientId,
        status: null,
      );

      return result.fold(
        (failure) => throw Exception(failure.message),
        (pagination) => pagination.data,
      );
    });
