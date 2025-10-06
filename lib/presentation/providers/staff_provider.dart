import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/constants/app_constants.dart';
import '../../core/di/injection.dart';
import '../../core/error/failures.dart';
import '../../data/models/staff_model.dart';
import '../../data/models/pagination_model.dart';
import '../../data/repositories/healthcare_repository.dart';
import '../../core/storage/local_storage_service.dart';

class StaffListState {
  final List<StaffModel> staff;
  final bool isLoading;
  final bool isRefreshing;
  final String? error;
  final bool hasMore;
  final int nextPage;
  final String? searchQuery;
  final String specialization;
  final String status;
  final String availability;

  const StaffListState({
    this.staff = const [],
    this.isLoading = false,
    this.isRefreshing = false,
    this.error,
    this.hasMore = false,
    this.nextPage = 1,
    this.searchQuery,
    this.specialization = 'all',
    this.status = 'all',
    this.availability = 'all',
  });

  bool get isInitialLoad => isLoading && staff.isEmpty;
  bool get showEmpty =>
      !isLoading && !isRefreshing && staff.isEmpty && error == null;

  StaffListState copyWith({
    List<StaffModel>? staff,
    bool? isLoading,
    bool? isRefreshing,
    String? error,
    bool clearError = false,
    bool? hasMore,
    int? nextPage,
    String? searchQuery,
    String? specialization,
    String? status,
    String? availability,
  }) {
    return StaffListState(
      staff: staff ?? this.staff,
      isLoading: isLoading ?? this.isLoading,
      isRefreshing: isRefreshing ?? this.isRefreshing,
      error: clearError ? null : (error ?? this.error),
      hasMore: hasMore ?? this.hasMore,
      nextPage: nextPage ?? this.nextPage,
      searchQuery: searchQuery ?? this.searchQuery,
      specialization: specialization ?? this.specialization,
      status: status ?? this.status,
      availability: availability ?? this.availability,
    );
  }
}

class StaffListNotifier extends StateNotifier<StaffListState> {
  StaffListNotifier(this._repository) : super(const StaffListState());

  final HealthcareRepository _repository;
  bool _isFetching = false;
  bool _cacheHydrated = false;
  static const _pageSize = 25;

  Future<void> load({bool refresh = false}) async {
    if (_isFetching) {
      if (!refresh) return;
    }

    if (!refresh && !state.hasMore && state.staff.isNotEmpty) {
      return;
    }

    var hasExisting = state.staff.isNotEmpty;

    if (!_cacheHydrated && !refresh && !hasExisting) {
      await _hydrateFromCache();
      hasExisting = state.staff.isNotEmpty;
    }

    final nextPage = refresh ? 1 : state.nextPage;

    if (refresh) {
      state = state.copyWith(
        isLoading: !hasExisting,
        isRefreshing: hasExisting,
        clearError: true,
        hasMore: false,
        nextPage: 1,
      );
    } else if (!hasExisting) {
      state = state.copyWith(isLoading: true, clearError: true);
    }

    _isFetching = true;
    try {
      final result = await _repository.getStaff(
        page: nextPage,
        perPage: _pageSize,
        search: state.searchQuery,
        specialization: state.specialization == 'all'
            ? null
            : state.specialization,
        status: state.status == 'all' ? null : state.status,
        availabilityStatus: state.availability == 'all'
            ? null
            : state.availability,
      );

      final localStorage = getIt<LocalStorageService>();

      await result.fold<Future<void>>(
        (failure) async {
          if (failure is NetworkFailure) {
            final cached = localStorage.getCachedStaff();
            if (cached != null) {
              try {
                final decoded = jsonDecode(cached);
                if (decoded is List) {
                  final staff = decoded
                      .whereType<Map<String, dynamic>>()
                      .map(StaffModel.fromJson)
                      .toList();

                  state = state.copyWith(
                    staff: staff,
                    isLoading: false,
                    isRefreshing: false,
                    hasMore: false,
                    nextPage: 1,
                    clearError: true,
                  );
                  return;
                }
              } catch (_) {
                // ignore cache parse errors
              }
            }
          }

          _handleFailure(failure, refresh: refresh);
        },
        (pagination) async {
          _handleSuccess(pagination, refresh: refresh);
          try {
            final payload = jsonEncode(
              pagination.data.map((staff) => staff.toJson()).toList(),
            );
            await localStorage.cacheStaff(payload);
          } catch (_) {
            // Ignore cache write errors
          }
        },
      );
    } catch (error) {
      _handleFailure(UnknownFailure(error.toString()), refresh: refresh);
    } finally {
      _isFetching = false;
    }
  }

  Future<void> refresh() => load(refresh: true);

  void updateSearch(String? query) {
    final normalized = query?.trim();
    if (normalized == state.searchQuery) return;
    state = state.copyWith(
      searchQuery: normalized?.isEmpty == true ? null : normalized,
      nextPage: 1,
    );
    load(refresh: true);
  }

  void updateFilters({
    String? specialization,
    String? status,
    String? availability,
  }) {
    state = state.copyWith(
      specialization: specialization ?? state.specialization,
      status: status ?? state.status,
      availability: availability ?? state.availability,
      nextPage: 1,
    );
    load(refresh: true);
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
      error: failure.message,
      nextPage: refresh ? 1 : state.nextPage,
    );
  }

  void _handleSuccess(
    PaginationModel<StaffModel> pagination, {
    required bool refresh,
  }) {
    final items = pagination.data;
    final merged = refresh ? items : [...state.staff, ...items];
    final hasMore = pagination.hasMore;
    final nextPage = hasMore
        ? pagination.currentPage + 1
        : pagination.currentPage;

    state = state.copyWith(
      staff: merged,
      isLoading: false,
      isRefreshing: false,
      hasMore: hasMore,
      nextPage: nextPage,
      clearError: true,
    );
  }

  Future<StaffModel> updateAvailability({
    required int staffId,
    required String availability,
    String? notes,
  }) async {
    final payload = <String, dynamic>{
      'availability_status': availability,
      if (notes != null && notes.isNotEmpty) 'notes': notes,
    };

    final result = await _repository.updateStaffAvailability(staffId, payload);

    return result.fold(
      (failure) {
        if (failure is NetworkFailure &&
            failure.message == AppConstants.offlineQueueMessage) {
          final existing = state.staff.firstWhere(
            (member) => member.id == staffId,
            orElse: () => throw Exception('Staff member not found locally'),
          );

          final updatedStaff = _applyLocalAvailabilityUpdate(
            existing,
            availability: availability,
            notes: notes,
          );

          final updatedList = state.staff.map((member) {
            return member.id == updatedStaff.id ? updatedStaff : member;
          }).toList();

          state = state.copyWith(staff: updatedList, clearError: true);
          return updatedStaff;
        }

        throw Exception(failure.message ?? 'Failed to update availability');
      },
      (updatedStaff) {
        final updatedList = state.staff.map((member) {
          return member.id == updatedStaff.id ? updatedStaff : member;
        }).toList();

        state = state.copyWith(staff: updatedList, clearError: true);
        return updatedStaff;
      },
    );
  }

  StaffModel _applyLocalAvailabilityUpdate(
    StaffModel staff, {
    required String availability,
    String? notes,
  }) {
    final updatedAt = DateTime.now().toIso8601String();
    return StaffModel(
      id: staff.id,
      userId: staff.userId,
      phone: staff.phone,
      specialization: staff.specialization,
      qualification: staff.qualification,
      experienceYears: staff.experienceYears,
      hourlyRate: staff.hourlyRate,
      status: staff.status,
      availabilityStatus: availability,
      workSchedule: staff.workSchedule,
      location: staff.location,
      department: staff.department,
      notes: notes?.isNotEmpty == true ? notes : staff.notes,
      createdAt: staff.createdAt,
      updatedAt: updatedAt,
      hireDate: staff.hireDate,
      photo: staff.photo,
      role: staff.role,
      user: staff.user,
      visitServices: staff.visitServices,
      assignedPatients: staff.assignedPatients,
    );
  }

  Future<void> _hydrateFromCache() async {
    final localStorage = getIt<LocalStorageService>();
    final cached = localStorage.getCachedStaff();

    if (cached == null) {
      _cacheHydrated = true;
      return;
    }

    try {
      final decoded = jsonDecode(cached);
      if (decoded is List) {
        final staff = decoded
            .whereType<Map<String, dynamic>>()
            .map(StaffModel.fromJson)
            .toList();

        if (staff.isNotEmpty) {
          state = state.copyWith(
            staff: staff,
            isLoading: false,
            isRefreshing: false,
            hasMore: false,
            nextPage: 1,
            clearError: true,
          );
        }
      }
    } catch (_) {
      // Ignore cache parse errors
    } finally {
      _cacheHydrated = true;
    }
  }
}

final staffListProvider =
    StateNotifierProvider.autoDispose<StaffListNotifier, StaffListState>((ref) {
      final repository = getIt<HealthcareRepository>();
      final notifier = StaffListNotifier(repository);
      notifier.load();
      return notifier;
    });

final staffDetailProvider = FutureProvider.autoDispose
    .family<StaffModel, String>((ref, id) async {
      final repository = getIt<HealthcareRepository>();
      final staffId = int.tryParse(id);
      if (staffId == null) {
        throw Exception('Invalid staff id');
      }

      final result = await repository.getStaffMember(staffId);
      return result.fold(
        (failure) => throw Exception(failure.message),
        (staff) => staff,
      );
    });
