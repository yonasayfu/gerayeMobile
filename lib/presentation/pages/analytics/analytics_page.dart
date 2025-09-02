import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:fl_chart/fl_chart.dart';

import '../../../core/constants/app_constants.dart';
import '../../widgets/healthcare/dashboard_stats_card.dart';

class AnalyticsPage extends ConsumerStatefulWidget {
  const AnalyticsPage({super.key});

  @override
  ConsumerState<AnalyticsPage> createState() => _AnalyticsPageState();
}

class _AnalyticsPageState extends ConsumerState<AnalyticsPage>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  String _selectedPeriod = 'week';

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 4, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    
    return Scaffold(
      appBar: AppBar(
        title: const Text('Analytics'),
        backgroundColor: theme.colorScheme.primary,
        foregroundColor: theme.colorScheme.onPrimary,
        actions: [
          PopupMenuButton<String>(
            initialValue: _selectedPeriod,
            onSelected: (value) => setState(() => _selectedPeriod = value),
            itemBuilder: (context) => [
              const PopupMenuItem(value: 'day', child: Text('Today')),
              const PopupMenuItem(value: 'week', child: Text('This Week')),
              const PopupMenuItem(value: 'month', child: Text('This Month')),
              const PopupMenuItem(value: 'year', child: Text('This Year')),
            ],
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(_getPeriodLabel()),
                  const Icon(Icons.arrow_drop_down),
                ],
              ),
            ),
          ),
        ],
        bottom: TabBar(
          controller: _tabController,
          tabs: const [
            Tab(text: 'Overview'),
            Tab(text: 'Patients'),
            Tab(text: 'Revenue'),
            Tab(text: 'Staff'),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          _buildOverviewTab(),
          _buildPatientsTab(),
          _buildRevenueTab(),
          _buildStaffTab(),
        ],
      ),
    );
  }

  Widget _buildOverviewTab() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildKPICards(),
          const SizedBox(height: 24),
          _buildVisitsChart(),
          const SizedBox(height: 24),
          _buildRevenueChart(),
        ],
      ),
    );
  }

  Widget _buildPatientsTab() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildPatientStats(),
          const SizedBox(height: 24),
          _buildPatientDemographics(),
          const SizedBox(height: 24),
          _buildPatientAcquisition(),
        ],
      ),
    );
  }

  Widget _buildRevenueTab() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildRevenueStats(),
          const SizedBox(height: 24),
          _buildRevenueByService(),
          const SizedBox(height: 24),
          _buildPaymentMethods(),
        ],
      ),
    );
  }

  Widget _buildStaffTab() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildStaffStats(),
          const SizedBox(height: 24),
          _buildStaffPerformance(),
          const SizedBox(height: 24),
          _buildWorkloadDistribution(),
        ],
      ),
    );
  }

  Widget _buildKPICards() {
    return DashboardStatsGrid(
      crossAxisCount: 2,
      childAspectRatio: 1.3,
      cards: [
        HealthcareStatsCards.totalPatients(
          count: '1,234',
          newToday: '+12',
        ),
        HealthcareStatsCards.todayVisits(
          count: '45',
          completed: '32',
        ),
        HealthcareStatsCards.revenue(
          amount: '\$12,450',
          trend: '+8.5%',
        ),
        HealthcareStatsCards.availableStaff(
          count: '18',
          total: '25',
        ),
      ],
    );
  }

  Widget _buildVisitsChart() {
    final theme = Theme.of(context);
    
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Visits Trend',
              style: theme.textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 16),
            SizedBox(
              height: 200,
              child: LineChart(
                LineChartData(
                  gridData: FlGridData(show: true),
                  titlesData: FlTitlesData(
                    leftTitles: AxisTitles(
                      sideTitles: SideTitles(showTitles: true),
                    ),
                    bottomTitles: AxisTitles(
                      sideTitles: SideTitles(showTitles: true),
                    ),
                    rightTitles: AxisTitles(
                      sideTitles: SideTitles(showTitles: false),
                    ),
                    topTitles: AxisTitles(
                      sideTitles: SideTitles(showTitles: false),
                    ),
                  ),
                  borderData: FlBorderData(show: true),
                  lineBarsData: [
                    LineChartBarData(
                      spots: _getVisitsData(),
                      isCurved: true,
                      color: theme.colorScheme.primary,
                      barWidth: 3,
                      dotData: FlDotData(show: false),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildRevenueChart() {
    final theme = Theme.of(context);
    
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Revenue by Service',
              style: theme.textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 16),
            SizedBox(
              height: 200,
              child: PieChart(
                PieChartData(
                  sections: _getRevenueData(),
                  centerSpaceRadius: 40,
                  sectionsSpace: 2,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPatientStats() {
    return DashboardStatsGrid(
      crossAxisCount: 2,
      childAspectRatio: 1.5,
      cards: [
        DashboardStatsCard(
          title: 'New Patients',
          value: '45',
          subtitle: 'This month',
          icon: Icons.person_add,
          color: Colors.green,
        ),
        DashboardStatsCard(
          title: 'Returning Patients',
          value: '189',
          subtitle: 'This month',
          icon: Icons.people,
          color: Colors.blue,
        ),
        DashboardStatsCard(
          title: 'Average Age',
          value: '42',
          subtitle: 'Years',
          icon: Icons.cake,
          color: Colors.orange,
        ),
        DashboardStatsCard(
          title: 'Patient Satisfaction',
          value: '4.8',
          subtitle: 'Out of 5',
          icon: Icons.star,
          color: Colors.amber,
        ),
      ],
    );
  }

  Widget _buildPatientDemographics() {
    final theme = Theme.of(context);
    
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Patient Demographics',
              style: theme.textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Gender Distribution',
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 8),
                      _buildDemographicItem('Male', '52%', Colors.blue),
                      _buildDemographicItem('Female', '48%', Colors.pink),
                    ],
                  ),
                ),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Age Groups',
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 8),
                      _buildDemographicItem('18-30', '25%', Colors.green),
                      _buildDemographicItem('31-50', '45%', Colors.orange),
                      _buildDemographicItem('51+', '30%', Colors.red),
                    ],
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDemographicItem(String label, String percentage, Color color) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          Container(
            width: 12,
            height: 12,
            decoration: BoxDecoration(
              color: color,
              shape: BoxShape.circle,
            ),
          ),
          const SizedBox(width: 8),
          Text(label),
          const Spacer(),
          Text(
            percentage,
            style: const TextStyle(fontWeight: FontWeight.bold),
          ),
        ],
      ),
    );
  }

  Widget _buildPatientAcquisition() {
    final theme = Theme.of(context);
    
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Patient Acquisition Sources',
              style: theme.textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 16),
            _buildAcquisitionItem('Referrals', '45%', Icons.people),
            _buildAcquisitionItem('Online Search', '30%', Icons.search),
            _buildAcquisitionItem('Social Media', '15%', Icons.share),
            _buildAcquisitionItem('Walk-ins', '10%', Icons.directions_walk),
          ],
        ),
      ),
    );
  }

  Widget _buildAcquisitionItem(String source, String percentage, IconData icon) {
    final theme = Theme.of(context);
    
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          Icon(icon, color: theme.colorScheme.primary),
          const SizedBox(width: 12),
          Expanded(child: Text(source)),
          Text(
            percentage,
            style: const TextStyle(fontWeight: FontWeight.bold),
          ),
        ],
      ),
    );
  }

  Widget _buildRevenueStats() {
    return DashboardStatsGrid(
      crossAxisCount: 2,
      childAspectRatio: 1.5,
      cards: [
        DashboardStatsCard(
          title: 'Total Revenue',
          value: '\$45,230',
          subtitle: 'This month',
          icon: Icons.attach_money,
          color: Colors.green,
          trend: '+12.5%',
          isPositiveTrend: true,
        ),
        DashboardStatsCard(
          title: 'Average per Visit',
          value: '\$185',
          subtitle: 'Per visit',
          icon: Icons.receipt,
          color: Colors.blue,
        ),
        DashboardStatsCard(
          title: 'Outstanding',
          value: '\$8,450',
          subtitle: 'Pending payments',
          icon: Icons.pending_actions,
          color: Colors.orange,
        ),
        DashboardStatsCard(
          title: 'Collection Rate',
          value: '94%',
          subtitle: 'Payment success',
          icon: Icons.check_circle,
          color: Colors.green,
        ),
      ],
    );
  }

  Widget _buildRevenueByService() {
    final theme = Theme.of(context);
    
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Revenue by Service Type',
              style: theme.textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 16),
            _buildRevenueServiceItem('Consultations', '\$18,500', '41%'),
            _buildRevenueServiceItem('Checkups', '\$12,300', '27%'),
            _buildRevenueServiceItem('Treatments', '\$9,800', '22%'),
            _buildRevenueServiceItem('Emergency', '\$4,630', '10%'),
          ],
        ),
      ),
    );
  }

  Widget _buildRevenueServiceItem(String service, String amount, String percentage) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          Expanded(child: Text(service)),
          Text(
            amount,
            style: const TextStyle(fontWeight: FontWeight.w600),
          ),
          const SizedBox(width: 16),
          Text(
            percentage,
            style: const TextStyle(
              fontWeight: FontWeight.bold,
              color: Colors.green,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPaymentMethods() {
    final theme = Theme.of(context);
    
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Payment Methods',
              style: theme.textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 16),
            _buildPaymentMethodItem('Insurance', '65%', Icons.health_and_safety),
            _buildPaymentMethodItem('Cash', '20%', Icons.money),
            _buildPaymentMethodItem('Card', '12%', Icons.credit_card),
            _buildPaymentMethodItem('Other', '3%', Icons.more_horiz),
          ],
        ),
      ),
    );
  }

  Widget _buildPaymentMethodItem(String method, String percentage, IconData icon) {
    final theme = Theme.of(context);
    
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          Icon(icon, color: theme.colorScheme.primary),
          const SizedBox(width: 12),
          Expanded(child: Text(method)),
          Text(
            percentage,
            style: const TextStyle(fontWeight: FontWeight.bold),
          ),
        ],
      ),
    );
  }

  Widget _buildStaffStats() {
    return DashboardStatsGrid(
      crossAxisCount: 2,
      childAspectRatio: 1.5,
      cards: [
        DashboardStatsCard(
          title: 'Total Staff',
          value: '25',
          subtitle: 'Active members',
          icon: Icons.people,
          color: Colors.blue,
        ),
        DashboardStatsCard(
          title: 'Avg Utilization',
          value: '78%',
          subtitle: 'Working hours',
          icon: Icons.schedule,
          color: Colors.green,
        ),
        DashboardStatsCard(
          title: 'Performance',
          value: '4.6',
          subtitle: 'Average rating',
          icon: Icons.star,
          color: Colors.amber,
        ),
        DashboardStatsCard(
          title: 'Efficiency',
          value: '92%',
          subtitle: 'Task completion',
          icon: Icons.trending_up,
          color: Colors.purple,
        ),
      ],
    );
  }

  Widget _buildStaffPerformance() {
    final theme = Theme.of(context);
    
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Top Performing Staff',
              style: theme.textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 16),
            _buildStaffPerformanceItem('Dr. Smith', '4.9', '45 visits'),
            _buildStaffPerformanceItem('Dr. Johnson', '4.8', '38 visits'),
            _buildStaffPerformanceItem('Nurse Williams', '4.7', '52 visits'),
            _buildStaffPerformanceItem('Dr. Brown', '4.6', '41 visits'),
          ],
        ),
      ),
    );
  }

  Widget _buildStaffPerformanceItem(String name, String rating, String visits) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          CircleAvatar(
            radius: 16,
            child: Text(name.split(' ').map((e) => e[0]).join()),
          ),
          const SizedBox(width: 12),
          Expanded(child: Text(name)),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.star, size: 16, color: Colors.amber),
                  Text(rating),
                ],
              ),
              Text(
                visits,
                style: const TextStyle(fontSize: 12, color: Colors.grey),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildWorkloadDistribution() {
    final theme = Theme.of(context);
    
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Workload Distribution',
              style: theme.textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 16),
            SizedBox(
              height: 200,
              child: BarChart(
                BarChartData(
                  alignment: BarChartAlignment.spaceAround,
                  maxY: 50,
                  barTouchData: BarTouchData(enabled: false),
                  titlesData: FlTitlesData(
                    show: true,
                    bottomTitles: AxisTitles(
                      sideTitles: SideTitles(
                        showTitles: true,
                        getTitlesWidget: (value, meta) {
                          const titles = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
                          return Text(titles[value.toInt()]);
                        },
                      ),
                    ),
                    leftTitles: AxisTitles(
                      sideTitles: SideTitles(showTitles: true),
                    ),
                    topTitles: AxisTitles(
                      sideTitles: SideTitles(showTitles: false),
                    ),
                    rightTitles: AxisTitles(
                      sideTitles: SideTitles(showTitles: false),
                    ),
                  ),
                  borderData: FlBorderData(show: false),
                  barGroups: _getWorkloadData(),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _getPeriodLabel() {
    switch (_selectedPeriod) {
      case 'day':
        return 'Today';
      case 'week':
        return 'This Week';
      case 'month':
        return 'This Month';
      case 'year':
        return 'This Year';
      default:
        return 'This Week';
    }
  }

  List<FlSpot> _getVisitsData() {
    return [
      const FlSpot(0, 10),
      const FlSpot(1, 15),
      const FlSpot(2, 12),
      const FlSpot(3, 18),
      const FlSpot(4, 22),
      const FlSpot(5, 16),
      const FlSpot(6, 20),
    ];
  }

  List<PieChartSectionData> _getRevenueData() {
    return [
      PieChartSectionData(
        color: Colors.blue,
        value: 40,
        title: 'Consultations\n40%',
        radius: 60,
      ),
      PieChartSectionData(
        color: Colors.green,
        value: 30,
        title: 'Checkups\n30%',
        radius: 60,
      ),
      PieChartSectionData(
        color: Colors.orange,
        value: 20,
        title: 'Treatments\n20%',
        radius: 60,
      ),
      PieChartSectionData(
        color: Colors.red,
        value: 10,
        title: 'Emergency\n10%',
        radius: 60,
      ),
    ];
  }

  List<BarChartGroupData> _getWorkloadData() {
    return List.generate(7, (index) {
      return BarChartGroupData(
        x: index,
        barRods: [
          BarChartRodData(
            toY: [25, 30, 28, 35, 32, 20, 15][index].toDouble(),
            color: Colors.blue,
            width: 16,
          ),
        ],
      );
    });
  }
}
