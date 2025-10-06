import 'dart:convert';

import 'package:dartz/dartz.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/constants/app_constants.dart';
import '../../core/di/injection.dart';
import '../../core/storage/local_storage_service.dart';
import '../../data/models/inventory_item_model.dart';
import '../../data/models/inventory_request_model.dart';
import '../../data/models/pagination_model.dart';
import '../../data/repositories/healthcare_repository.dart';
import '../../core/error/failures.dart';

class InventoryListState {
  final List<InventoryItemModel> items;
  final bool isLoading;
  final bool isRefreshing;
  final String? error;
  final bool hasMore;
  final int nextPage;
  final String? searchQuery;
  final String? category;
  final String? status;

  const InventoryListState({
    this.items = const [],
    this.isLoading = false,
    this.isRefreshing = false,
    this.error,
    this.hasMore = false,
    this.nextPage = 1,
    this.searchQuery,
    this.category,
    this.status,
  });

  bool get isInitialLoad => isLoading && items.isEmpty;
  bool get showEmpty =>
      !isLoading && !isRefreshing && items.isEmpty && error == null;

  InventoryListState copyWith({
    List<InventoryItemModel>? items,
    bool? isLoading,
    bool? isRefreshing,
    String? error,
    bool clearError = false,
    bool? hasMore,
    int? nextPage,
    String? searchQuery,
    String? category,
    String? status,
  }) {
    return InventoryListState(
      items: items ?? this.items,
      isLoading: isLoading ?? this.isLoading,
      isRefreshing: isRefreshing ?? this.isRefreshing,
      error: clearError ? null : (error ?? this.error),
      hasMore: hasMore ?? this.hasMore,
      nextPage: nextPage ?? this.nextPage,
      searchQuery: searchQuery ?? this.searchQuery,
      category: category ?? this.category,
      status: status ?? this.status,
    );
  }
}

class InventoryListNotifier extends StateNotifier<InventoryListState> {
  InventoryListNotifier(this._repository) : super(const InventoryListState());

  final HealthcareRepository _repository;
  bool _isFetching = false;
  bool _cacheHydrated = false;
  static const _pageSize = 25;

  Future<void> load({bool refresh = false}) async {
    if (_isFetching) {
      if (!refresh) return;
    }

    var hasExisting = state.items.isNotEmpty;
    final nextPage = refresh ? 1 : state.nextPage;

    if (!_cacheHydrated && !refresh && !hasExisting) {
      await _hydrateFromCache();
      hasExisting = state.items.isNotEmpty;
    }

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
      final result = await _repository.getInventoryItems(
        page: nextPage,
        perPage: _pageSize,
        search: state.searchQuery,
        category: state.category,
        status: state.status,
        lowStock: null,
      );

      final localStorage = getIt<LocalStorageService>();

      await result.fold<Future<void>>(
        (failure) async {
          if (failure is NetworkFailure) {
            final cached = localStorage.getCachedInventoryItems();
            if (cached != null) {
              try {
                final decoded = jsonDecode(cached);
                if (decoded is List) {
                  final items = decoded
                      .whereType<Map<String, dynamic>>()
                      .map(InventoryItemModel.fromJson)
                      .toList();

                  state = state.copyWith(
                    items: items,
                    isLoading: false,
                    isRefreshing: false,
                    clearError: true,
                    hasMore: false,
                    nextPage: 1,
                  );
                  return;
                }
              } catch (_) {
                // Ignore cache parse errors and fall back to default failure handling
              }
            }
          }

          _handleFailure(failure, refresh: refresh);
        },
        (pagination) async {
          _handleSuccess(pagination, refresh: refresh);

          if (refresh || nextPage == 1) {
            try {
              final payload = jsonEncode(
                pagination.data.map((item) => item.toJson()).toList(),
              );
              await localStorage.cacheInventoryItems(payload);
            } catch (_) {
              // Ignore cache write errors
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

  void updateSearch(String? value) {
    final query = value?.trim();
    if (query == state.searchQuery) return;
    state = state.copyWith(
      searchQuery: query?.isEmpty == true ? null : query,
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
      error: failure.message,
      nextPage: refresh ? 1 : state.nextPage,
    );
  }

  void _handleSuccess(
    PaginationModel<InventoryItemModel> pagination, {
    required bool refresh,
  }) {
    final items = pagination.data;
    final merged = refresh ? items : [...state.items, ...items];
    final hasMore = pagination.hasMore;
    final nextPage = hasMore
        ? pagination.currentPage + 1
        : pagination.currentPage;

    state = state.copyWith(
      items: merged,
      isLoading: false,
      isRefreshing: false,
      hasMore: hasMore,
      nextPage: nextPage,
      clearError: true,
    );
  }

  Future<InventoryItemModel> adjustStock({
    required InventoryItemModel item,
    required String adjustmentType,
    required int quantity,
    required String reason,
    String? referenceNumber,
    String? notes,
  }) async {
    final payload = <String, dynamic>{
      'adjustment_type': adjustmentType,
      'quantity': quantity,
      'reason': reason,
      if (referenceNumber != null && referenceNumber.isNotEmpty)
        'reference_number': referenceNumber,
      if (notes != null && notes.isNotEmpty) 'notes': notes,
    };

    final result = await _repository.adjustInventoryStock(item.id, payload);

    return result.fold(
      (failure) {
        if (failure is NetworkFailure &&
            failure.message == AppConstants.offlineQueueMessage) {
          final updatedItem = _applyLocalStockAdjustment(
            item,
            adjustmentType: adjustmentType,
            quantity: quantity,
          );

          final updatedItems = state.items.map((existing) {
            return existing.id == updatedItem.id ? updatedItem : existing;
          }).toList();

          state = state.copyWith(items: updatedItems, clearError: true);
          return updatedItem;
        }

        throw Exception(failure.message ?? 'Failed to adjust stock');
      },
      (updatedItem) {
        final updatedItems = state.items.map((existing) {
          return existing.id == updatedItem.id ? updatedItem : existing;
        }).toList();
        state = state.copyWith(items: updatedItems, clearError: true);
        return updatedItem;
      },
    );
  }

  Future<InventoryRequestModel> createRequest({
    required int itemId,
    required int quantity,
    required String purpose,
    String? notes,
    String? itemNotes,
  }) async {
    final payload = <String, dynamic>{
      'purpose': purpose,
      if (notes != null && notes.isNotEmpty) 'notes': notes,
      'items': [
        {
          'inventory_item_id': itemId,
          'quantity_requested': quantity,
          if (itemNotes != null && itemNotes.isNotEmpty) 'notes': itemNotes,
        },
      ],
    };

    final result = await _repository.createInventoryRequest(payload);

    return result.fold((failure) {
      if (failure is NetworkFailure &&
          failure.message == AppConstants.offlineQueueMessage) {
        return _buildQueuedInventoryRequest(
          itemId: itemId,
          quantity: quantity,
          notes: notes,
          purpose: purpose,
        );
      }

      throw Exception(failure.message ?? 'Failed to create inventory request');
    }, (request) => request);
  }

  InventoryItemModel _applyLocalStockAdjustment(
    InventoryItemModel item, {
    required String adjustmentType,
    required int quantity,
  }) {
    final delta = adjustmentType.toLowerCase() == 'decrease'
        ? -quantity
        : quantity;
    final newQuantity = (item.quantityOnHand + delta)
        .clamp(0, double.infinity)
        .toInt();
    final isLowStock = newQuantity <= item.reorderLevel;
    final updatedAt = DateTime.now().toIso8601String();

    return InventoryItemModel(
      id: item.id,
      name: item.name,
      description: item.description,
      category: item.category,
      type: item.type,
      serialNumber: item.serialNumber,
      status: item.status,
      quantityOnHand: newQuantity,
      reorderLevel: item.reorderLevel,
      isLowStock: isLowStock,
      purchaseDate: item.purchaseDate,
      warrantyExpiry: item.warrantyExpiry,
      assignedToType: item.assignedToType,
      assignedToId: item.assignedToId,
      lastMaintenanceDate: item.lastMaintenanceDate,
      nextMaintenanceDue: item.nextMaintenanceDue,
      maintenanceSchedule: item.maintenanceSchedule,
      notes: item.notes,
      supplierId: item.supplierId,
      supplier: item.supplier,
      createdAt: item.createdAt,
      updatedAt: updatedAt,
    );
  }

  InventoryRequestModel _buildQueuedInventoryRequest({
    required int itemId,
    required int quantity,
    required String purpose,
    String? notes,
  }) {
    final tempId = -DateTime.now().millisecondsSinceEpoch;
    final nowIso = DateTime.now().toIso8601String();
    return InventoryRequestModel(
      id: tempId,
      itemId: itemId,
      requesterId: null,
      approverId: null,
      quantityRequested: quantity,
      quantityApproved: null,
      reason: notes?.isNotEmpty == true ? notes : purpose,
      status: 'pending',
      priority: 'normal',
      neededByDate: null,
      approvedAt: null,
      fulfilledAt: null,
      item: null,
      requester: null,
      approver: null,
      createdAt: nowIso,
      updatedAt: nowIso,
    );
  }

  Future<void> _hydrateFromCache() async {
    final localStorage = getIt<LocalStorageService>();
    final cached = localStorage.getCachedInventoryItems();

    if (cached == null) {
      _cacheHydrated = true;
      return;
    }

    try {
      final decoded = jsonDecode(cached);
      if (decoded is List) {
        final items = decoded
            .whereType<Map<String, dynamic>>()
            .map(InventoryItemModel.fromJson)
            .toList();

        if (items.isNotEmpty) {
          state = state.copyWith(
            items: items,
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

  Future<Either<Failure, Map<String, dynamic>>> exportInventory(
      {String format = 'json'}) async {
    final filters = <String, dynamic>{};
    if (state.category != null && state.category!.isNotEmpty) {
      filters['category'] = state.category;
    }
    if (state.status != null && state.status!.isNotEmpty) {
      filters['status'] = state.status;
    }

    final payload = <String, dynamic>{
      'model': 'inventory_items',
      'format': format,
      if (filters.isNotEmpty) 'filters': filters,
    };

    return await _repository.bulkExport(payload);
  }
}

final inventoryListProvider =
    StateNotifierProvider.autoDispose<
      InventoryListNotifier,
      InventoryListState
    >((ref) {
      final repository = getIt<HealthcareRepository>();
      final notifier = InventoryListNotifier(repository);
      notifier.load();
      return notifier;
    });

final lowStockItemsProvider = Provider.autoDispose<List<InventoryItemModel>>((
  ref,
) {
  final state = ref.watch(inventoryListProvider);
  return state.items.where((item) => item.isLowStock).toList();
});

final inventoryRequestsProvider =
    FutureProvider.autoDispose<List<InventoryRequestModel>>((ref) async {
      final repository = getIt<HealthcareRepository>();
      final localStorage = getIt<LocalStorageService>();

      final result = await repository.getInventoryRequests(
        page: 1,
        perPage: 20,
      );

      return await result.fold<Future<List<InventoryRequestModel>>>(
        (failure) async {
          if (failure is NetworkFailure) {
            final cached = localStorage.getCachedInventoryRequests();
            if (cached != null) {
              try {
                final decoded = jsonDecode(cached);
                if (decoded is List) {
                  return decoded
                      .whereType<Map<String, dynamic>>()
                      .map(InventoryRequestModel.fromJson)
                      .toList();
                }
              } catch (_) {
                // fall through to throw below
              }
            }
          }

          throw Exception(failure.message ?? AppConstants.genericErrorMessage);
        },
        (pagination) async {
          try {
            final payload = jsonEncode(
              pagination.data.map((request) => request.toJson()).toList(),
            );
            await localStorage.cacheInventoryRequests(payload);
          } catch (_) {
            // Ignore cache write errors
          }

          return pagination.data;
        },
      );
    });
