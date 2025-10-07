import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/router/app_router.dart';
import '../../../core/analytics/analytics_service.dart';
import '../../../core/di/injection.dart';
import '../../../core/error/failures.dart';
import '../../../core/sync/background_sync_service.dart';
import '../../../core/sync/sync_service.dart';
import '../../../data/models/visit_service_model.dart';
import '../../../data/repositories/healthcare_repository.dart';
import '../../providers/persona_provider.dart';
import '../../providers/visit_provider.dart';
import '../../widgets/common/role_restricted_banner.dart';
import '../../widgets/healthcare/visit_card.dart';

class VisitsPage extends ConsumerStatefulWidget {
  const VisitsPage({super.key});

  @override
  ConsumerState<VisitsPage> createState() => _VisitsPageState();
}

class _VisitsPageState extends ConsumerState<VisitsPage>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  final ScrollController _scrollController = ScrollController();
  final Set<int> _pendingActions = <int>{};
  String _selectedServiceType = 'all';
  String _selectedPriority = 'all';
  DateTime? _filterStartDate;
  DateTime? _filterEndDate;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 4, vsync: this);
    _tabController.addListener(() {
      if (_tabController.indexIsChanging) return;
      final tab = VisitTab.values[_tabController.index];
      getIt<AnalyticsService>().logEvent(
        'visits_tab_viewed',
        params: {'tab': tab.name},
      );
    });
    final filters = ref.read(visitFiltersProvider);
    _selectedServiceType = filters.serviceType;
    _selectedPriority = filters.priority;
    _filterStartDate = filters.startDate != null
        ? DateTime.tryParse(filters.startDate!)
        : null;
    _filterEndDate = filters.endDate != null
        ? DateTime.tryParse(filters.endDate!)
        : null;
  }

  @override
  void dispose() {
    _tabController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final persona = ref.watch(mobilePersonaProvider);
    final tabs = VisitTab.values;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Visits'),
        backgroundColor: theme.colorScheme.primary,
        foregroundColor: theme.colorScheme.onPrimary,
        actions: [
          IconButton(
            icon: const Icon(Icons.qr_code_scanner),
            onPressed: () => AppNavigation.toScanner(context),
          ),
          IconButton(
            icon: const Icon(Icons.filter_list),
            onPressed: _showFilterDialog,
          ),
          if (persona == MobilePersona.superAdmin)
            IconButton(
              icon: const Icon(Icons.add),
              onPressed: () => AppNavigation.toVisitCreate(context),
            ),
        ],
        bottom: TabBar(
          controller: _tabController,
          tabs: tabs.map((tab) => Tab(text: _tabLabel(tab))).toList(),
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: tabs.map(_buildVisitsList).toList(),
      ),
      floatingActionButton: persona == MobilePersona.superAdmin
          ? FloatingActionButton(
              onPressed: () => AppNavigation.toVisitCreate(context),
              child: const Icon(Icons.add),
            )
          : null,
    );
  }

  Widget _buildVisitsList(VisitTab tab) {
    final persona = ref.watch(mobilePersonaProvider);
    final visitsAsync = ref.watch(visitListProvider(tab));

    return visitsAsync.when(
      data: (visits) {
        if (visits.isEmpty) {
          return _buildEmptyState(tab);
        }

        final listView = RefreshIndicator(
          onRefresh: () async => ref.refresh(visitListProvider(tab).future),
          child: ListView.builder(
            controller: _scrollController,
            padding: const EdgeInsets.all(8),
            itemCount: visits.length,
            itemBuilder: (context, index) {
              final visit = visits[index];
              return VisitCard(
                visit: visit,
                showActions: persona != MobilePersona.patient,
                onTap: () =>
                    AppNavigation.toVisitDetail(context, visit.id.toString()),
                onCheckIn: () => _checkInVisit(visit),
                onCheckOut: () => _checkOutVisit(visit),
                onComplete:
                    visit.isInProgress &&
                            visit.hasCheckoutSummary &&
                            !_pendingActions.contains(visit.id)
                        ? () => _completeVisit(visit)
                        : null,
                onCancel:
                    (visit.isScheduled || visit.isInProgress) &&
                        !_pendingActions.contains(visit.id)
                    ? () => _cancelVisit(visit)
                    : null,
              );
            },
          ),
        );

        if (persona == MobilePersona.patient) {
          return Column(
            children: [
              const RoleRestrictedBanner(
                message:
                    'Visit check-in, completion, and cancellation actions are available to care staff only. You can review your scheduled visits here.',
              ),
              Expanded(child: listView),
            ],
          );
        }

        return listView;
      },
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (error, stack) => _buildErrorState(tab, error),
    );
  }

  Widget _buildEmptyState(VisitTab tab) {
    final theme = Theme.of(context);
    String message;
    IconData icon;

    switch (tab) {
      case VisitTab.today:
        message = 'No visits scheduled for today';
        icon = Icons.today_outlined;
        break;
      case VisitTab.scheduled:
        message = 'No upcoming visits scheduled';
        icon = Icons.schedule_outlined;
        break;
      case VisitTab.inProgress:
        message = 'No visits currently in progress';
        icon = Icons.play_circle_outline;
        break;
      case VisitTab.completed:
        message = 'No completed visits';
        icon = Icons.check_circle_outline;
        break;
    }

    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            icon,
            size: 64,
            color: theme.colorScheme.onSurface.withOpacity(0.4),
          ),
          const SizedBox(height: 16),
          Text(
            message,
            style: theme.textTheme.titleLarge?.copyWith(
              color: theme.colorScheme.onSurface.withOpacity(0.6),
            ),
          ),
          const SizedBox(height: 24),
          if (ref.read(mobilePersonaProvider) == MobilePersona.superAdmin)
            ElevatedButton.icon(
              onPressed: () => AppNavigation.toVisitCreate(context),
              icon: const Icon(Icons.add),
              label: const Text('Schedule Visit'),
            ),
        ],
      ),
    );
  }

  Widget _buildErrorState(VisitTab tab, Object error) {
    final theme = Theme.of(context);

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.cloud_off,
              size: 48,
              color: theme.colorScheme.onSurface.withOpacity(0.4),
            ),
            const SizedBox(height: 16),
            Text(
              'Unable to load ${_tabLabel(tab).toLowerCase()} visits',
              style: theme.textTheme.titleMedium,
            ),
            const SizedBox(height: 8),
            Text(
              error.toString(),
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurface.withOpacity(0.6),
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 16),
            ElevatedButton.icon(
              onPressed: () => ref.refresh(visitListProvider(tab)),
              icon: const Icon(Icons.refresh),
              label: const Text('Retry'),
            ),
          ],
        ),
      ),
    );
  }

  String _tabLabel(VisitTab tab) {
    switch (tab) {
      case VisitTab.today:
        return 'Today';
      case VisitTab.scheduled:
        return 'Scheduled';
      case VisitTab.inProgress:
        return 'In Progress';
      case VisitTab.completed:
        return 'Completed';
    }
  }

  void _showFilterDialog() {
    final localizations = MaterialLocalizations.of(context);
    String tempServiceType = _selectedServiceType;
    String tempPriority = _selectedPriority;
    DateTime? tempStart = _filterStartDate;
    DateTime? tempEnd = _filterEndDate;

    showDialog(
      context: context,
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (context, setState) {
            return AlertDialog(
              title: const Text('Filter Visits'),
              content: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    DropdownButtonFormField<String>(
                      value: tempServiceType,
                      decoration: const InputDecoration(
                        labelText: 'Service Type',
                        border: OutlineInputBorder(),
                      ),
                      items: const [
                        DropdownMenuItem(
                          value: 'all',
                          child: Text('All types'),
                        ),
                        DropdownMenuItem(
                          value: 'general',
                          child: Text('General'),
                        ),
                        DropdownMenuItem(
                          value: 'follow_up',
                          child: Text('Follow-up'),
                        ),
                        DropdownMenuItem(
                          value: 'telehealth',
                          child: Text('Telehealth'),
                        ),
                        DropdownMenuItem(
                          value: 'home_visit',
                          child: Text('Home visit'),
                        ),
                      ],
                      onChanged: (value) {
                        if (value != null) {
                          setState(() => tempServiceType = value);
                        }
                      },
                    ),
                    const SizedBox(height: 16),
                    DropdownButtonFormField<String>(
                      value: tempPriority,
                      decoration: const InputDecoration(
                        labelText: 'Priority',
                        border: OutlineInputBorder(),
                      ),
                      items: const [
                        DropdownMenuItem(
                          value: 'all',
                          child: Text('All priorities'),
                        ),
                        DropdownMenuItem(
                          value: 'normal',
                          child: Text('Normal'),
                        ),
                        DropdownMenuItem(value: 'high', child: Text('High')),
                        DropdownMenuItem(
                          value: 'urgent',
                          child: Text('Urgent'),
                        ),
                        DropdownMenuItem(
                          value: 'emergency',
                          child: Text('Emergency'),
                        ),
                      ],
                      onChanged: (value) {
                        if (value != null) {
                          setState(() => tempPriority = value);
                        }
                      },
                    ),
                    const SizedBox(height: 16),
                    Text(
                      'Date Range',
                      style: Theme.of(context).textTheme.titleSmall,
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        Expanded(
                          child: OutlinedButton.icon(
                            onPressed: () async {
                              final date = await showDatePicker(
                                context: context,
                                initialDate: tempStart ?? DateTime.now(),
                                firstDate: DateTime(DateTime.now().year - 1),
                                lastDate: DateTime(DateTime.now().year + 1),
                              );
                              if (date != null) {
                                setState(() {
                                  tempStart = date;
                                  if (tempEnd != null &&
                                      tempEnd!.isBefore(tempStart!)) {
                                    tempEnd = tempStart;
                                  }
                                });
                              }
                            },
                            icon: const Icon(Icons.event),
                            label: Text(
                              tempStart == null
                                  ? 'Start date'
                                  : localizations.formatMediumDate(tempStart!),
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: OutlinedButton.icon(
                            onPressed: () async {
                              final date = await showDatePicker(
                                context: context,
                                initialDate:
                                    tempEnd ?? tempStart ?? DateTime.now(),
                                firstDate: DateTime(DateTime.now().year - 1),
                                lastDate: DateTime(DateTime.now().year + 1),
                              );
                              if (date != null) {
                                setState(() {
                                  tempEnd = date;
                                  if (tempStart != null &&
                                      tempEnd!.isBefore(tempStart!)) {
                                    tempStart = tempEnd;
                                  }
                                });
                              }
                            },
                            icon: const Icon(Icons.event_available),
                            label: Text(
                              tempEnd == null
                                  ? 'End date'
                                  : localizations.formatMediumDate(tempEnd!),
                            ),
                          ),
                        ),
                      ],
                    ),
                    if (tempStart != null || tempEnd != null)
                      Align(
                        alignment: Alignment.centerRight,
                        child: TextButton(
                          onPressed: () => setState(() {
                            tempStart = null;
                            tempEnd = null;
                          }),
                          child: const Text('Clear dates'),
                        ),
                      ),
                  ],
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(dialogContext),
                  child: const Text('Close'),
                ),
                ElevatedButton(
                  onPressed: () {
                    setState(() {
                      _selectedServiceType = tempServiceType;
                      _selectedPriority = tempPriority;
                      _filterStartDate = tempStart;
                      _filterEndDate = tempEnd;
                    });
                    Navigator.pop(dialogContext);
                    _applyFilters();
                  },
                  child: const Text('Apply filters'),
                ),
              ],
            );
          },
        );
      },
    );
  }

  void _applyFilters() {
    final filters = VisitFilters(
      serviceType: _selectedServiceType,
      priority: _selectedPriority,
      startDate: _filterStartDate?.toIso8601String().split('T').first,
      endDate: _filterEndDate?.toIso8601String().split('T').first,
    );

    ref.read(visitFiltersProvider.notifier).state = filters;

    for (final tab in VisitTab.values) {
      ref.invalidate(visitListProvider(tab));
    }
  }

  void _checkInVisit(VisitServiceModel visit) {
    AppNavigation.toVisitCheckIn(context, visit.id.toString());
  }

  void _checkOutVisit(VisitServiceModel visit) {
    AppNavigation.toVisitCheckOut(context, visit.id.toString());
  }

  Future<void> _completeVisit(VisitServiceModel visit) async {
    if (_pendingActions.contains(visit.id)) {
      return;
    }

    final confirm =
        await showDialog<bool>(
          context: context,
          builder: (context) => AlertDialog(
            title: const Text('Complete visit'),
            content: Text(
              'Mark the visit with ${visit.patientName} as completed?',
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(context).pop(false),
                child: const Text('Cancel'),
              ),
              ElevatedButton(
                onPressed: () => Navigator.of(context).pop(true),
                child: const Text('Complete'),
              ),
            ],
          ),
        ) ??
        false;

    if (!confirm) {
      return;
    }

    setState(() => _pendingActions.add(visit.id));

    try {
      final repository = getIt<HealthcareRepository>();
      final analytics = getIt<AnalyticsService>();
      final completionPayload = <String, dynamic>{};

      final result = await repository.completeVisit(
        visit.id,
        completionPayload,
      );

      await result.fold<Future<void>>(
        (failure) async {
          if (failure is! NetworkFailure) {
            throw Exception(failure.message);
          }

          final queue = getIt<OfflineQueueManager>();
          await queue.queueOfflineOperation(
            'visit_actions',
            SyncOperation.create,
            {'id': visit.id, 'action': 'complete', ...completionPayload},
          );
          analytics.logEvent(
            'visit_complete_queued',
            params: {'visit_id': visit.id},
          );
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text(
                  'Offline mode detected. Visit completion queued for sync.',
                ),
              ),
            );
          }
        },
        (updatedVisit) async {
          analytics.logEvent('visit_completed', params: {'visit_id': visit.id});
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text('Visit marked as completed.'),
                backgroundColor: Colors.green,
              ),
            );
          }
        },
      );

      if (mounted) {
        _refreshVisitData(visit.id);
      }
    } catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(error.toString())));
      }
    } finally {
      if (mounted) {
        setState(() => _pendingActions.remove(visit.id));
      }
    }
  }

  Future<void> _cancelVisit(VisitServiceModel visit) async {
    if (_pendingActions.contains(visit.id)) {
      return;
    }

    final reasonController = TextEditingController();
    final shouldCancel =
        await showDialog<bool>(
          context: context,
          builder: (dialogContext) {
            return StatefulBuilder(
              builder: (context, setState) {
                return AlertDialog(
                  title: const Text('Cancel visit'),
                  content: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Text('Provide a reason for cancelling this visit.'),
                      const SizedBox(height: 12),
                      TextField(
                        controller: reasonController,
                        maxLines: 3,
                        decoration: const InputDecoration(
                          labelText: 'Cancellation reason',
                          border: OutlineInputBorder(),
                        ),
                      ),
                    ],
                  ),
                  actions: [
                    TextButton(
                      onPressed: () => Navigator.of(dialogContext).pop(false),
                      child: const Text('Keep Visit'),
                    ),
                    ElevatedButton(
                      onPressed: () => Navigator.of(dialogContext).pop(true),
                      child: const Text('Cancel Visit'),
                    ),
                  ],
                );
              },
            );
          },
        ) ??
        false;

    if (!shouldCancel) {
      reasonController.dispose();
      return;
    }

    setState(() => _pendingActions.add(visit.id));

    try {
      final repository = getIt<HealthcareRepository>();
      final analytics = getIt<AnalyticsService>();
      final trimmedReason = reasonController.text.trim();
      final cancelPayload = <String, dynamic>{
        if (trimmedReason.isNotEmpty) 'cancellation_reason': trimmedReason,
      };

      final result = await repository.cancelVisit(
        visit.id,
        reason: trimmedReason.isEmpty ? null : trimmedReason,
      );

      await result.fold<Future<void>>(
        (failure) async {
          if (failure is! NetworkFailure) {
            throw Exception(failure.message);
          }

          final queue = getIt<OfflineQueueManager>();
          await queue.queueOfflineOperation(
            'visit_actions',
            SyncOperation.create,
            {'id': visit.id, 'action': 'cancel', ...cancelPayload},
          );
          analytics.logEvent(
            'visit_cancel_queued',
            params: {'visit_id': visit.id},
          );
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text(
                  'Offline mode detected. Visit cancellation queued for sync.',
                ),
              ),
            );
          }
        },
        (_) async {
          analytics.logEvent('visit_cancelled', params: {'visit_id': visit.id});
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text('Visit cancelled.'),
                backgroundColor: Colors.redAccent,
              ),
            );
          }
        },
      );

      if (mounted) {
        _refreshVisitData(visit.id);
      }
    } catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(error.toString())));
      }
    } finally {
      reasonController.dispose();
      if (mounted) {
        setState(() => _pendingActions.remove(visit.id));
      }
    }
  }

  void _refreshVisitData(int visitId) {
    for (final tab in VisitTab.values) {
      ref.invalidate(visitListProvider(tab));
    }
    ref.invalidate(visitDetailProvider(visitId.toString()));
  }
}
