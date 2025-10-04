import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/router/app_router.dart';
import '../../../core/analytics/analytics_service.dart';
import '../../../core/di/injection.dart';
import '../../providers/persona_provider.dart';
import '../../providers/visit_provider.dart';
import '../../widgets/healthcare/visit_card.dart';
import '../../../data/models/visit_service_model.dart';

class VisitsPage extends ConsumerStatefulWidget {
  const VisitsPage({super.key});

  @override
  ConsumerState<VisitsPage> createState() => _VisitsPageState();
}

class _VisitsPageState extends ConsumerState<VisitsPage>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  final ScrollController _scrollController = ScrollController();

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
          tabs: tabs
              .map(
                (tab) => Tab(text: _tabLabel(tab)),
              )
              .toList(),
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

        return RefreshIndicator(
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
                onTap: () => AppNavigation.toVisitDetail(context, visit.id.toString()),
                onCheckIn: () => _checkInVisit(visit),
                onCheckOut: () => _checkOutVisit(visit),
                onComplete: () => _completeVisit(visit),
                onCancel: () => _cancelVisit(visit),
              );
            },
          ),
        );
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
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Filter Visits'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Add filter options here
            const Text('Filter options will be implemented here'),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Apply'),
          ),
        ],
      ),
    );
  }

  void _checkInVisit(VisitServiceModel visit) {
    AppNavigation.toVisitCheckIn(context, visit.id.toString());
  }

  void _checkOutVisit(VisitServiceModel visit) {
    AppNavigation.toVisitCheckOut(context, visit.id.toString());
  }

  void _completeVisit(VisitServiceModel visit) {
    // Implement complete visit logic
  }

  void _cancelVisit(VisitServiceModel visit) {
    // Implement cancel visit logic
  }
}
