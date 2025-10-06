import 'dart:async';
import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/constants/app_constants.dart';
import '../../core/di/injection.dart';
import '../../core/error/failures.dart';
import '../../data/models/marketing_campaign_model.dart';
import '../../data/models/marketing_lead_model.dart';
import '../../data/models/marketing_analytics_model.dart';
import '../../data/models/pagination_model.dart';
import '../../data/repositories/healthcare_repository.dart';
import '../../data/models/patient_model.dart';
import '../../core/storage/local_storage_service.dart';

class MarketingCampaignListState {
  final List<MarketingCampaignModel> campaigns;
  final bool isLoading;
  final bool isRefreshing;
  final bool isLoadingMore;
  final String? error;
  final bool hasMore;
  final int nextPage;
  final String? searchQuery;
  final String status;

  const MarketingCampaignListState({
    this.campaigns = const [],
    this.isLoading = false,
    this.isRefreshing = false,
    this.isLoadingMore = false,
    this.error,
    this.hasMore = false,
    this.nextPage = 1,
    this.searchQuery,
    this.status = 'all',
  });

  bool get isInitialLoading => isLoading && campaigns.isEmpty;
  bool get showEmpty => !isLoading && campaigns.isEmpty && error == null;

  MarketingCampaignListState copyWith({
    List<MarketingCampaignModel>? campaigns,
    bool? isLoading,
    bool? isRefreshing,
    bool? isLoadingMore,
    String? error,
    bool clearError = false,
    bool? hasMore,
    int? nextPage,
    String? searchQuery,
    String? status,
  }) {
    return MarketingCampaignListState(
      campaigns: campaigns ?? this.campaigns,
      isLoading: isLoading ?? this.isLoading,
      isRefreshing: isRefreshing ?? this.isRefreshing,
      isLoadingMore: isLoadingMore ?? this.isLoadingMore,
      error: clearError ? null : (error ?? this.error),
      hasMore: hasMore ?? this.hasMore,
      nextPage: nextPage ?? this.nextPage,
      searchQuery: searchQuery ?? this.searchQuery,
      status: status ?? this.status,
    );
  }
}

class MarketingCampaignListNotifier
    extends StateNotifier<MarketingCampaignListState> {
  MarketingCampaignListNotifier(this._repository)
    : super(const MarketingCampaignListState());

  final HealthcareRepository _repository;
  bool _isFetching = false;
  bool _cacheHydrated = false;
  bool _cacheHydrated = false;

  Future<void> load({bool refresh = false}) async {
    if (_isFetching && !refresh) {
      return;
    }

    var hasExisting = state.campaigns.isNotEmpty;
    if (!_cacheHydrated && !refresh && !hasExisting) {
      await _hydrateFromCache();
      hasExisting = state.campaigns.isNotEmpty;
    }

    final nextPage = refresh ? 1 : state.nextPage;

    if (refresh) {
      state = state.copyWith(
        isLoading: !hasExisting,
        isRefreshing: hasExisting,
        isLoadingMore: false,
        clearError: true,
        hasMore: false,
        nextPage: 1,
      );
    } else if (!hasExisting) {
      state = state.copyWith(isLoading: true, clearError: true);
    } else {
      state = state.copyWith(isLoadingMore: true, clearError: true);
    }

    _isFetching = true;

    try {
      final result = await _repository.getMarketingCampaigns(
        page: nextPage,
        perPage: AppConstants.defaultPageSize,
        search: state.searchQuery,
        status: _mapCampaignStatus(state.status),
      );

      final localStorage = getIt<LocalStorageService>();

      await result.fold<Future<void>>(
        (failure) async {
          if (failure is NetworkFailure) {
            final cached = localStorage.getCachedMarketingCampaigns();
            if (cached != null) {
              try {
                final decoded = jsonDecode(cached) as List<dynamic>;
                final campaigns = decoded
                    .whereType<Map<String, dynamic>>()
                    .map(MarketingCampaignModel.fromJson)
                    .toList();

                state = state.copyWith(
                  campaigns: campaigns,
                  isLoading: false,
                  isRefreshing: false,
                  isLoadingMore: false,
                  hasMore: false,
                  nextPage: 1,
                  clearError: true,
                );
                return;
              } catch (_) {
                // ignore parse errors and fall back to failure handler
              }
            }
          }

          _handleFailure(failure, refresh: refresh);
        },
        (pagination) async {
          _handleCampaignSuccess(pagination, refresh: refresh);
          if (refresh || nextPage == 1) {
            try {
              final payload = jsonEncode(
                pagination.data.map((campaign) => campaign.toJson()).toList(),
              );
              await localStorage.cacheMarketingCampaigns(payload);
            } catch (_) {
              // ignore cache write errors
            }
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

  Future<void> loadMore() => load();

  void updateStatus(String status) {
    if (status == state.status) {
      return;
    }
    state = state.copyWith(status: status, nextPage: 1, hasMore: false);
    load(refresh: true);
  }

  void updateSearch(String? query) {
    final normalized = query?.trim();
    if (normalized == state.searchQuery) {
      return;
    }
    state = state.copyWith(
      searchQuery: normalized?.isEmpty == true ? null : normalized,
      nextPage: 1,
      hasMore: false,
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
      isLoadingMore: false,
      error: failure.message,
      nextPage: refresh ? 1 : state.nextPage,
    );
  }

  void _handleCampaignSuccess(
    PaginationModel<MarketingCampaignModel> pagination, {
    required bool refresh,
  }) {
    final items = pagination.data;
    final combined = refresh ? items : [...state.campaigns, ...items];
    final hasMore = pagination.hasMore;
    final nextPage = hasMore
        ? pagination.currentPage + 1
        : pagination.currentPage;

    state = state.copyWith(
      campaigns: combined,
      isLoading: false,
      isRefreshing: false,
      isLoadingMore: false,
      hasMore: hasMore,
      nextPage: nextPage,
      clearError: true,
    );
  }

  String? _mapCampaignStatus(String status) {
    switch (status) {
      case 'active':
        return 'Active';
      case 'paused':
        return 'Paused';
      case 'completed':
        return 'Completed';
      case 'draft':
        return 'Draft';
      default:
        return null;
    }
  }

  Future<void> _hydrateFromCache() async {
    final localStorage = getIt<LocalStorageService>();
    final cached = localStorage.getCachedMarketingCampaigns();
    if (cached == null) {
      _cacheHydrated = true;
      return;
    }

    try {
      final decoded = jsonDecode(cached) as List<dynamic>;
      final campaigns = decoded
          .whereType<Map<String, dynamic>>()
          .map(MarketingCampaignModel.fromJson)
          .toList();

      if (campaigns.isNotEmpty) {
        state = state.copyWith(
          campaigns: campaigns,
          isLoading: false,
          isRefreshing: false,
          isLoadingMore: false,
          hasMore: false,
          nextPage: 1,
          clearError: true,
        );
      }
    } catch (_) {
      // ignore corrupted cache
    } finally {
      _cacheHydrated = true;
    }
  }
}

class MarketingLeadListState {
  final List<MarketingLeadModel> leads;
  final bool isLoading;
  final bool isRefreshing;
  final bool isLoadingMore;
  final String? error;
  final bool hasMore;
  final int nextPage;
  final String? searchQuery;
  final String status;
  final bool showConvertedOnly;
  final bool isCreatingLead;
  final Set<int> convertingLeadIds;

  const MarketingLeadListState({
    this.leads = const [],
    this.isLoading = false,
    this.isRefreshing = false,
    this.isLoadingMore = false,
    this.error,
    this.hasMore = false,
    this.nextPage = 1,
    this.searchQuery,
    this.status = 'all',
    this.showConvertedOnly = false,
    this.isCreatingLead = false,
    this.convertingLeadIds = const <int>{},
  });

  bool get isInitialLoading => isLoading && leads.isEmpty;
  bool get showEmpty => !isLoading && leads.isEmpty && error == null;

  MarketingLeadListState copyWith({
    List<MarketingLeadModel>? leads,
    bool? isLoading,
    bool? isRefreshing,
    bool? isLoadingMore,
    String? error,
    bool clearError = false,
    bool? hasMore,
    int? nextPage,
    String? searchQuery,
    String? status,
    bool? showConvertedOnly,
    bool? isCreatingLead,
    Set<int>? convertingLeadIds,
  }) {
    return MarketingLeadListState(
      leads: leads ?? this.leads,
      isLoading: isLoading ?? this.isLoading,
      isRefreshing: isRefreshing ?? this.isRefreshing,
      isLoadingMore: isLoadingMore ?? this.isLoadingMore,
      error: clearError ? null : (error ?? this.error),
      hasMore: hasMore ?? this.hasMore,
      nextPage: nextPage ?? this.nextPage,
      searchQuery: searchQuery ?? this.searchQuery,
      status: status ?? this.status,
      showConvertedOnly: showConvertedOnly ?? this.showConvertedOnly,
      isCreatingLead: isCreatingLead ?? this.isCreatingLead,
      convertingLeadIds: convertingLeadIds ?? this.convertingLeadIds,
    );
  }
}

class MarketingLeadListNotifier extends StateNotifier<MarketingLeadListState> {
  MarketingLeadListNotifier(this._repository)
    : super(const MarketingLeadListState());

  final HealthcareRepository _repository;
  bool _isFetching = false;

  Future<void> load({bool refresh = false}) async {
    if (_isFetching && !refresh) {
      return;
    }

    var hasExisting = state.leads.isNotEmpty;
    if (!_cacheHydrated && !refresh && !hasExisting) {
      await _hydrateFromLeadsCache();
      hasExisting = state.leads.isNotEmpty;
    }

    final nextPage = refresh ? 1 : state.nextPage;

    if (refresh) {
      state = state.copyWith(
        isLoading: !hasExisting,
        isRefreshing: hasExisting,
        isLoadingMore: false,
        clearError: true,
        hasMore: false,
        nextPage: 1,
      );
    } else if (!hasExisting) {
      state = state.copyWith(isLoading: true, clearError: true);
    } else {
      state = state.copyWith(isLoadingMore: true, clearError: true);
    }

    _isFetching = true;

    try {
      final result = await _repository.getMarketingLeads(
        page: nextPage,
        perPage: AppConstants.defaultPageSize,
        search: state.searchQuery,
        status: _mapLeadStatus(state.status),
        converted: state.showConvertedOnly ? true : null,
      );

      final localStorage = getIt<LocalStorageService>();

      await result.fold<Future<void>>(
        (failure) async {
          if (failure is NetworkFailure) {
            final cached = localStorage.getCachedMarketingLeads();
            if (cached != null) {
              try {
                final decoded = jsonDecode(cached) as List<dynamic>;
                final leads = decoded
                    .whereType<Map<String, dynamic>>()
                    .map(MarketingLeadModel.fromJson)
                    .toList();

                state = state.copyWith(
                  leads: leads,
                  isLoading: false,
                  isRefreshing: false,
                  isLoadingMore: false,
                  hasMore: false,
                  nextPage: 1,
                  clearError: true,
                );
                return;
              } catch (_) {
                // ignore corrupted cache
              }
            }
          }

          _handleFailure(failure, refresh: refresh);
        },
        (pagination) async {
          _handleLeadSuccess(pagination, refresh: refresh);
          if (refresh || nextPage == 1) {
            try {
              final payload = jsonEncode(
                pagination.data.map((lead) => lead.toJson()).toList(),
              );
              await localStorage.cacheMarketingLeads(payload);
            } catch (_) {
              // ignore cache errors
            }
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

  Future<void> loadMore() => load();

  void updateStatus(String status) {
    if (status == state.status) {
      return;
    }
    state = state.copyWith(status: status, nextPage: 1, hasMore: false);
    load(refresh: true);
  }

  void updateSearch(String? query) {
    final normalized = query?.trim();
    if (normalized == state.searchQuery) {
      return;
    }
    state = state.copyWith(
      searchQuery: normalized?.isEmpty == true ? null : normalized,
      nextPage: 1,
      hasMore: false,
    );
    load(refresh: true);
  }

  void toggleConvertedOnly(bool value) {
    if (value == state.showConvertedOnly) {
      return;
    }
    state = state.copyWith(
      showConvertedOnly: value,
      nextPage: 1,
      hasMore: false,
    );
    load(refresh: true);
  }

  Future<MarketingLeadModel> createLead(Map<String, dynamic> leadData) async {
    if (state.isCreatingLead) {
      throw Exception('A lead is already being created.');
    }

    state = state.copyWith(isCreatingLead: true, clearError: true);

    final result = await _repository.createLead(leadData);

    return result.fold(
      (failure) {
        state = state.copyWith(isCreatingLead: false, error: failure.message);
        throw Exception(failure.message ?? 'Failed to create lead');
      },
      (lead) {
        state = state.copyWith(isCreatingLead: false);
        unawaited(load(refresh: true));
        return lead;
      },
    );
  }

  Future<PatientModel> convertLead(
    int leadId, {
    Map<String, dynamic>? conversionData,
  }) async {
    final updated = {...state.convertingLeadIds, leadId};
    state = state.copyWith(convertingLeadIds: updated, clearError: true);

    final result = await _repository.convertLead(
      leadId,
      conversionData ?? const {},
    );

    return result.fold(
      (failure) {
        final nextSet = {...state.convertingLeadIds}..remove(leadId);
        state = state.copyWith(
          convertingLeadIds: nextSet,
          error: failure.message,
        );
        throw Exception(failure.message ?? 'Failed to convert lead');
      },
      (patient) {
        final nextSet = {...state.convertingLeadIds}..remove(leadId);
        state = state.copyWith(convertingLeadIds: nextSet);
        unawaited(load(refresh: true));
        return patient;
      },
    );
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

  void _handleLeadSuccess(
    PaginationModel<MarketingLeadModel> pagination, {
    required bool refresh,
  }) {
    final items = pagination.data;
    final combined = refresh ? items : [...state.leads, ...items];
    final hasMore = pagination.hasMore;
    final nextPage = hasMore
        ? pagination.currentPage + 1
        : pagination.currentPage;

    state = state.copyWith(
      leads: combined,
      isLoading: false,
      isRefreshing: false,
      isLoadingMore: false,
      hasMore: hasMore,
      nextPage: nextPage,
      clearError: true,
    );
  }

  String? _mapLeadStatus(String status) {
    switch (status) {
      case 'new':
        return 'New';
      case 'contacted':
        return 'Contacted';
      case 'qualified':
        return 'Qualified';
      case 'converted':
        return 'Converted';
      case 'lost':
        return 'Lost';
      default:
        return null;
    }
  }

  Future<void> _hydrateFromLeadsCache() async {
    final localStorage = getIt<LocalStorageService>();
    final cached = localStorage.getCachedMarketingLeads();
    if (cached == null) {
      _cacheHydrated = true;
      return;
    }

    try {
      final decoded = jsonDecode(cached) as List<dynamic>;
      final leads = decoded
          .whereType<Map<String, dynamic>>()
          .map(MarketingLeadModel.fromJson)
          .toList();

      if (leads.isNotEmpty) {
        state = state.copyWith(
          leads: leads,
          isLoading: false,
          isRefreshing: false,
          isLoadingMore: false,
          hasMore: false,
          nextPage: 1,
          clearError: true,
        );
      }
    } catch (_) {
      // ignore corrupted cache
    } finally {
      _cacheHydrated = true;
    }
  }
}

final marketingCampaignsProvider =
    StateNotifierProvider.autoDispose<
      MarketingCampaignListNotifier,
      MarketingCampaignListState
    >((ref) {
      final repository = getIt<HealthcareRepository>();
      final notifier = MarketingCampaignListNotifier(repository);
      notifier.load();
      return notifier;
    });

final marketingLeadsProvider =
    StateNotifierProvider.autoDispose<
      MarketingLeadListNotifier,
      MarketingLeadListState
    >((ref) {
      final repository = getIt<HealthcareRepository>();
      final notifier = MarketingLeadListNotifier(repository);
      notifier.load();
      return notifier;
    });

final marketingAnalyticsProvider =
    FutureProvider.autoDispose<MarketingAnalyticsModel>((ref) async {
      final repository = getIt<HealthcareRepository>();
      final localStorage = getIt<LocalStorageService>();

      final result = await repository.getMarketingAnalytics();

      return await result.fold<Future<MarketingAnalyticsModel>>(
        (failure) async {
          if (failure is NetworkFailure) {
            final cached = localStorage.getCachedMarketingAnalytics();
            if (cached != null) {
              try {
                final decoded = jsonDecode(cached) as Map<String, dynamic>;
                return MarketingAnalyticsModel.fromJson(decoded);
              } catch (_) {
                // ignore corrupted cache
              }
            }
          }

          throw Exception(failure.message);
        },
        (analytics) async {
          try {
            await localStorage.cacheMarketingAnalytics(
              jsonEncode(analytics.toJson()),
            );
          } catch (_) {
            // ignore cache write errors
          }

          return analytics;
        },
      );
    });
