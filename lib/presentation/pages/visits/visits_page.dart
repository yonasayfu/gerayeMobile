import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/router/app_router.dart';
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

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 4, vsync: this);
    _loadVisits();
  }

  @override
  void dispose() {
    _tabController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  void _loadVisits() {
    // Load visits from provider
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    
    return Scaffold(
      appBar: AppBar(
        title: const Text('Visits'),
        backgroundColor: theme.colorScheme.primary,
        foregroundColor: theme.colorScheme.onPrimary,
        actions: [
          IconButton(
            icon: const Icon(Icons.filter_list),
            onPressed: _showFilterDialog,
          ),
          IconButton(
            icon: const Icon(Icons.add),
            onPressed: () => AppNavigation.toVisitCreate(context),
          ),
        ],
        bottom: TabBar(
          controller: _tabController,
          tabs: const [
            Tab(text: 'Today'),
            Tab(text: 'Scheduled'),
            Tab(text: 'In Progress'),
            Tab(text: 'Completed'),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          _buildVisitsList('today'),
          _buildVisitsList('scheduled'),
          _buildVisitsList('in_progress'),
          _buildVisitsList('completed'),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => AppNavigation.toVisitCreate(context),
        child: const Icon(Icons.add),
      ),
    );
  }

  Widget _buildVisitsList(String status) {
    // Mock data based on status
    final visits = _getMockVisits(status);
    
    if (visits.isEmpty) {
      return _buildEmptyState(status);
    }
    
    return RefreshIndicator(
      onRefresh: () async => _loadVisits(),
      child: ListView.builder(
        controller: _scrollController,
        padding: const EdgeInsets.all(8),
        itemCount: visits.length,
        itemBuilder: (context, index) {
          final visit = visits[index];
          return VisitCard(
            visit: visit,
            onTap: () => AppNavigation.toVisitDetail(context, visit['id'].toString()),
            onCheckIn: () => _checkInVisit(visit),
            onCheckOut: () => _checkOutVisit(visit),
            onComplete: () => _completeVisit(visit),
            onCancel: () => _cancelVisit(visit),
          );
        },
      ),
    );
  }

  Widget _buildEmptyState(String status) {
    final theme = Theme.of(context);
    String message;
    IconData icon;
    
    switch (status) {
      case 'today':
        message = 'No visits scheduled for today';
        icon = Icons.today_outlined;
        break;
      case 'scheduled':
        message = 'No upcoming visits scheduled';
        icon = Icons.schedule_outlined;
        break;
      case 'in_progress':
        message = 'No visits currently in progress';
        icon = Icons.play_circle_outline;
        break;
      case 'completed':
        message = 'No completed visits';
        icon = Icons.check_circle_outline;
        break;
      default:
        message = 'No visits found';
        icon = Icons.medical_services_outlined;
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
          ElevatedButton.icon(
            onPressed: () => AppNavigation.toVisitCreate(context),
            icon: const Icon(Icons.add),
            label: const Text('Schedule Visit'),
          ),
        ],
      ),
    );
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

  void _checkInVisit(Map<String, dynamic> visit) {
    AppNavigation.toVisitCheckIn(context, visit['id'].toString());
  }

  void _checkOutVisit(Map<String, dynamic> visit) {
    AppNavigation.toVisitCheckOut(context, visit['id'].toString());
  }

  void _completeVisit(Map<String, dynamic> visit) {
    // Implement complete visit logic
  }

  void _cancelVisit(Map<String, dynamic> visit) {
    // Implement cancel visit logic
  }

  List<Map<String, dynamic>> _getMockVisits(String status) {
    // Return mock data based on status
    switch (status) {
      case 'today':
        return [
          {
            'id': 1,
            'patient_name': 'John Doe',
            'service_type': 'consultation',
            'status': 'scheduled',
            'priority': 'normal',
            'visit_date': DateTime.now().toIso8601String().split('T')[0],
            'scheduled_start_time': '09:00:00',
            'scheduled_end_time': '10:00:00',
          },
        ];
      case 'scheduled':
        return [
          {
            'id': 2,
            'patient_name': 'Jane Smith',
            'service_type': 'checkup',
            'status': 'scheduled',
            'priority': 'normal',
            'visit_date': DateTime.now().add(const Duration(days: 1)).toIso8601String().split('T')[0],
            'scheduled_start_time': '14:00:00',
            'scheduled_end_time': '15:00:00',
          },
        ];
      default:
        return [];
    }
  }
}
