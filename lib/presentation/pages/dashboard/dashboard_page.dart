import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/router/app_router.dart';
import '../../widgets/healthcare/dashboard_stats_card.dart';
import '../../widgets/common/loading_widget.dart';
import '../../widgets/common/error_widget.dart';

class DashboardPage extends ConsumerStatefulWidget {
  const DashboardPage({super.key});

  @override
  ConsumerState<DashboardPage> createState() => _DashboardPageState();
}

class _DashboardPageState extends ConsumerState<DashboardPage> {
  @override
  void initState() {
    super.initState();
    // Load dashboard data
    WidgetsBinding.instance.addPostFrameCallback((_) {
      // ref.read(dashboardProvider.notifier).loadDashboardData();
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    
    return Scaffold(
      appBar: AppBar(
        title: const Text('Dashboard'),
        backgroundColor: theme.colorScheme.primary,
        foregroundColor: theme.colorScheme.onPrimary,
        actions: [
          IconButton(
            icon: const Icon(Icons.notifications_outlined),
            onPressed: () => AppNavigation.toNotifications(context),
          ),
          IconButton(
            icon: const Icon(Icons.emergency_outlined),
            onPressed: () => AppNavigation.toEmergency(context),
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: () async {
          // Refresh dashboard data
        },
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(AppConstants.defaultPadding),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Welcome section
              _buildWelcomeSection(context),
              
              const SizedBox(height: 24),
              
              // Quick stats
              _buildQuickStats(context),
              
              const SizedBox(height: 24),
              
              // Quick actions
              _buildQuickActions(context),
              
              const SizedBox(height: 24),
              
              // Recent activities
              _buildRecentActivities(context),
              
              const SizedBox(height: 24),
              
              // Alerts and notifications
              _buildAlertsSection(context),
            ],
          ),
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showQuickActionMenu(context),
        child: const Icon(Icons.add),
      ),
    );
  }

  Widget _buildWelcomeSection(BuildContext context) {
    final theme = Theme.of(context);
    
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            theme.colorScheme.primary.withOpacity(0.1),
            theme.colorScheme.secondary.withOpacity(0.1),
          ],
        ),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Welcome back!',
            style: theme.textTheme.headlineSmall?.copyWith(
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Here\'s what\'s happening with your healthcare operations today.',
            style: theme.textTheme.bodyMedium?.copyWith(
              color: theme.colorScheme.onSurface.withOpacity(0.7),
            ),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Icon(
                Icons.access_time,
                size: 16,
                color: theme.colorScheme.onSurface.withOpacity(0.6),
              ),
              const SizedBox(width: 4),
              Text(
                'Last updated: ${DateTime.now().toString().substring(0, 16)}',
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.onSurface.withOpacity(0.6),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildQuickStats(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Today\'s Overview',
          style: Theme.of(context).textTheme.titleLarge?.copyWith(
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 16),
        DashboardStatsGrid(
          crossAxisCount: 2,
          childAspectRatio: 1.3,
          cards: [
            HealthcareStatsCards.totalPatients(
              count: '1,234',
              newToday: '12',
              onTap: () => AppNavigation.toPatients(context),
            ),
            HealthcareStatsCards.todayVisits(
              count: '45',
              completed: '32',
              onTap: () => AppNavigation.toVisits(context),
            ),
            HealthcareStatsCards.availableStaff(
              count: '18',
              total: '25',
              onTap: () => AppNavigation.toStaff(context),
            ),
            HealthcareStatsCards.revenue(
              amount: '\$12,450',
              trend: '+8.5%',
              onTap: () => AppNavigation.toAnalytics(context),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildQuickActions(BuildContext context) {
    final theme = Theme.of(context);
    
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Quick Actions',
          style: theme.textTheme.titleLarge?.copyWith(
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 16),
        GridView.count(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          crossAxisCount: 3,
          crossAxisSpacing: 12,
          mainAxisSpacing: 12,
          childAspectRatio: 1.1,
          children: [
            _buildQuickActionCard(
              context,
              'New Patient',
              Icons.person_add_outlined,
              () => AppNavigation.toPatientCreate(context),
            ),
            _buildQuickActionCard(
              context,
              'Schedule Visit',
              Icons.calendar_today_outlined,
              () => AppNavigation.toVisitCreate(context),
            ),
            _buildQuickActionCard(
              context,
              'Emergency',
              Icons.emergency_outlined,
              () => AppNavigation.toEmergency(context),
              color: const Color(AppConstants.emergencyColorValue),
            ),
            _buildQuickActionCard(
              context,
              'Messages',
              Icons.message_outlined,
              () => AppNavigation.toMessages(context),
            ),
            _buildQuickActionCard(
              context,
              'Inventory',
              Icons.inventory_2_outlined,
              () => AppNavigation.toInventory(context),
            ),
            _buildQuickActionCard(
              context,
              'Analytics',
              Icons.analytics_outlined,
              () => AppNavigation.toAnalytics(context),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildQuickActionCard(
    BuildContext context,
    String title,
    IconData icon,
    VoidCallback onTap, {
    Color? color,
  }) {
    final theme = Theme.of(context);
    final cardColor = color ?? theme.colorScheme.primary;
    
    return Card(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                cardColor.withOpacity(0.1),
                cardColor.withOpacity(0.05),
              ],
            ),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                icon,
                size: 32,
                color: cardColor,
              ),
              const SizedBox(height: 8),
              Text(
                title,
                style: theme.textTheme.bodySmall?.copyWith(
                  fontWeight: FontWeight.w600,
                  color: cardColor,
                ),
                textAlign: TextAlign.center,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildRecentActivities(BuildContext context) {
    final theme = Theme.of(context);
    
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Recent Activities',
              style: theme.textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            TextButton(
              onPressed: () {
                // Navigate to full activity log
              },
              child: const Text('View All'),
            ),
          ],
        ),
        const SizedBox(height: 16),
        ListView.separated(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: 5,
          separatorBuilder: (context, index) => const SizedBox(height: 8),
          itemBuilder: (context, index) {
            return _buildActivityItem(context, index);
          },
        ),
      ],
    );
  }

  Widget _buildActivityItem(BuildContext context, int index) {
    final theme = Theme.of(context);
    
    final activities = [
      {
        'title': 'New patient registered',
        'subtitle': 'John Doe - 2 minutes ago',
        'icon': Icons.person_add_outlined,
        'color': Colors.green,
      },
      {
        'title': 'Visit completed',
        'subtitle': 'Sarah Johnson - 15 minutes ago',
        'icon': Icons.check_circle_outline,
        'color': Colors.blue,
      },
      {
        'title': 'Staff checked in',
        'subtitle': 'Dr. Smith - 1 hour ago',
        'icon': Icons.login,
        'color': Colors.orange,
      },
      {
        'title': 'Insurance claim approved',
        'subtitle': 'Claim #12345 - 2 hours ago',
        'icon': Icons.approval,
        'color': Colors.green,
      },
      {
        'title': 'Low stock alert',
        'subtitle': 'Medical supplies - 3 hours ago',
        'icon': Icons.warning_outlined,
        'color': Colors.red,
      },
    ];
    
    final activity = activities[index];
    
    return Card(
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: (activity['color'] as Color).withOpacity(0.1),
          child: Icon(
            activity['icon'] as IconData,
            color: activity['color'] as Color,
            size: 20,
          ),
        ),
        title: Text(
          activity['title'] as String,
          style: theme.textTheme.bodyMedium?.copyWith(
            fontWeight: FontWeight.w600,
          ),
        ),
        subtitle: Text(
          activity['subtitle'] as String,
          style: theme.textTheme.bodySmall?.copyWith(
            color: theme.colorScheme.onSurface.withOpacity(0.6),
          ),
        ),
        trailing: Icon(
          Icons.chevron_right,
          color: theme.colorScheme.onSurface.withOpacity(0.4),
        ),
        onTap: () {
          // Navigate to activity details
        },
      ),
    );
  }

  Widget _buildAlertsSection(BuildContext context) {
    final theme = Theme.of(context);
    
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Alerts & Notifications',
          style: theme.textTheme.titleLarge?.copyWith(
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 16),
        DashboardStatsGrid(
          crossAxisCount: 2,
          childAspectRatio: 1.5,
          cards: [
            HealthcareStatsCards.pendingClaims(
              count: '8',
              amount: '\$4,250',
              onTap: () => AppNavigation.toInsurance(context),
            ),
            HealthcareStatsCards.lowStockItems(
              count: '3',
              onTap: () => AppNavigation.toInventory(context),
            ),
            HealthcareStatsCards.emergencyAlerts(
              count: '0',
              onTap: () => AppNavigation.toEmergency(context),
            ),
            HealthcareStatsCards.unreadMessages(
              count: '12',
              onTap: () => AppNavigation.toMessages(context),
            ),
          ],
        ),
      ],
    );
  }

  void _showQuickActionMenu(BuildContext context) {
    showModalBottomSheet(
      context: context,
      builder: (context) => Container(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              'Quick Actions',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 20),
            GridView.count(
              shrinkWrap: true,
              crossAxisCount: 3,
              crossAxisSpacing: 16,
              mainAxisSpacing: 16,
              children: [
                _buildQuickActionCard(
                  context,
                  'New Patient',
                  Icons.person_add_outlined,
                  () {
                    Navigator.pop(context);
                    AppNavigation.toPatientCreate(context);
                  },
                ),
                _buildQuickActionCard(
                  context,
                  'Schedule Visit',
                  Icons.calendar_today_outlined,
                  () {
                    Navigator.pop(context);
                    AppNavigation.toVisitCreate(context);
                  },
                ),
                _buildQuickActionCard(
                  context,
                  'Emergency',
                  Icons.emergency_outlined,
                  () {
                    Navigator.pop(context);
                    AppNavigation.toEmergency(context);
                  },
                  color: const Color(AppConstants.emergencyColorValue),
                ),
              ],
            ),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }
}
