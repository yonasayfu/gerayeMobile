import 'package:flutter/material.dart';

class DoctorProfilePage extends StatelessWidget {
  const DoctorProfilePage({super.key});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: ListView(
        children: [
          // Profile Header
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                children: [
                  const CircleAvatar(
                    radius: 50,
                    child: Icon(Icons.medical_services, size: 50),
                  ),
                  const SizedBox(height: 16),
                  Text('Dr. Sarah Smith', style: Theme.of(context).textTheme.headlineSmall),
                  const Text('Cardiologist • License: MD-12345'),
                  const SizedBox(height: 16),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: [
                      _buildStatItem(context, 'Patients', '156'),
                      _buildStatItem(context, 'Experience', '15 yrs'),
                      _buildStatItem(context, 'Rating', '4.9'),
                    ],
                  ),
                  const SizedBox(height: 16),
                  ElevatedButton.icon(
                    onPressed: () {},
                    icon: const Icon(Icons.edit),
                    label: const Text('Edit Profile'),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),

          // Professional Information
          _buildInfoSection(context, 'Professional Information', [
            _buildInfoItem('Specialization', 'Cardiology'),
            _buildInfoItem('Department', 'Cardiology Department'),
            _buildInfoItem('License Number', 'MD-12345'),
            _buildInfoItem('Years of Experience', '15 years'),
            _buildInfoItem('Education', 'Harvard Medical School'),
            _buildInfoItem('Certifications', 'Board Certified Cardiologist'),
          ]),
          const SizedBox(height: 16),

          // Contact Information
          _buildInfoSection(context, 'Contact Information', [
            _buildInfoItem('Email', 'dr.smith@gerayehealthcare.com'),
            _buildInfoItem('Phone', '+1 (555) 123-4567'),
            _buildInfoItem('Office', 'Room 301, Cardiology Wing'),
            _buildInfoItem('Emergency Contact', '+1 (555) 987-6543'),
          ]),
          const SizedBox(height: 16),

          // Schedule & Availability
          _buildInfoSection(context, 'Schedule & Availability', [
            ListTile(
              leading: const Icon(Icons.schedule),
              title: const Text('Working Hours'),
              subtitle: const Text('Monday-Friday: 8:00 AM - 6:00 PM'),
              trailing: const Icon(Icons.arrow_forward_ios),
              onTap: () {},
            ),
            ListTile(
              leading: const Icon(Icons.event_available),
              title: const Text('Availability Status'),
              subtitle: const Text('Available'),
              trailing: Switch(value: true, onChanged: (value) {}),
            ),
            ListTile(
              leading: const Icon(Icons.event_busy),
              title: const Text('Time Off Requests'),
              subtitle: const Text('No pending requests'),
              trailing: const Icon(Icons.arrow_forward_ios),
              onTap: () {},
            ),
          ]),
          const SizedBox(height: 16),

          // Performance & Statistics
          _buildInfoSection(context, 'Performance & Statistics', [
            _buildInfoItem('Patients This Month', '45'),
            _buildInfoItem('Average Rating', '4.9/5.0'),
            _buildInfoItem('Completed Appointments', '1,234'),
            _buildInfoItem('Success Rate', '98%'),
          ]),
          const SizedBox(height: 16),

          // Settings
          _buildInfoSection(context, 'Settings', [
            ListTile(
              leading: const Icon(Icons.notifications),
              title: const Text('Notifications'),
              trailing: Switch(value: true, onChanged: (value) {}),
            ),
            ListTile(
              leading: const Icon(Icons.security),
              title: const Text('Privacy Settings'),
              trailing: const Icon(Icons.arrow_forward_ios),
              onTap: () {},
            ),
            ListTile(
              leading: const Icon(Icons.help),
              title: const Text('Help & Support'),
              trailing: const Icon(Icons.arrow_forward_ios),
              onTap: () {},
            ),
            ListTile(
              leading: const Icon(Icons.logout, color: Colors.red),
              title: const Text('Logout', style: TextStyle(color: Colors.red)),
              onTap: () {},
            ),
          ]),
        ],
      ),
    );
  }

  Widget _buildStatItem(BuildContext context, String label, String value) {
    return Column(
      children: [
        Text(value, style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold)),
        Text(label, style: const TextStyle(fontSize: 12)),
      ],
    );
  }

  Widget _buildInfoSection(BuildContext context, String title, List<Widget> items) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title, style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold)),
            const SizedBox(height: 16),
            ...items,
          ],
        ),
      ),
    );
  }

  Widget _buildInfoItem(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 120,
            child: Text(label, style: const TextStyle(fontWeight: FontWeight.w500)),
          ),
          Expanded(child: Text(value)),
        ],
      ),
    );
  }
}

class AdminDashboard extends StatefulWidget {
  const AdminDashboard({super.key});

  @override
  State<AdminDashboard> createState() => _AdminDashboardState();
}

class _AdminDashboardState extends State<AdminDashboard> {
  int _currentIndex = 0;

  final List<Widget> _pages = [
    const AdminHomePage(),
    const SystemOverviewPage(),
    const StaffManagementPage(),
    const AdminMessagesPage(),
    const AdminSettingsPage(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Admin Dashboard'),
        actions: [
          IconButton(
            onPressed: () => _showSystemAlerts(context),
            icon: const Icon(Icons.warning, color: Colors.orange),
          ),
          IconButton(
            onPressed: () => _showNotifications(context),
            icon: const Icon(Icons.notifications),
          ),
        ],
      ),
      body: IndexedStack(
        index: _currentIndex,
        children: _pages,
      ),
      bottomNavigationBar: BottomNavigationBar(
        type: BottomNavigationBarType.fixed,
        currentIndex: _currentIndex,
        onTap: (index) => setState(() => _currentIndex = index),
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.dashboard), label: 'Dashboard'),
          BottomNavigationBarItem(icon: Icon(Icons.monitor), label: 'System'),
          BottomNavigationBarItem(icon: Icon(Icons.group), label: 'Staff'),
          BottomNavigationBarItem(icon: Icon(Icons.message), label: 'Messages'),
          BottomNavigationBarItem(icon: Icon(Icons.settings), label: 'Settings'),
        ],
      ),
    );
  }

  void _showSystemAlerts(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Row(
          children: [
            Icon(Icons.warning, color: Colors.orange),
            SizedBox(width: 8),
            Text('System Alerts'),
          ],
        ),
        content: const Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: Icon(Icons.storage, color: Colors.red),
              title: Text('Low Storage'),
              subtitle: Text('Server storage at 85%'),
            ),
            ListTile(
              leading: Icon(Icons.update, color: Colors.blue),
              title: Text('System Update Available'),
              subtitle: Text('Version 2.1.0 ready to install'),
            ),
            ListTile(
              leading: Icon(Icons.backup, color: Colors.green),
              title: Text('Backup Completed'),
              subtitle: Text('Daily backup successful'),
            ),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Close')),
        ],
      ),
    );
  }

  void _showNotifications(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Admin Notifications'),
        content: const Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: Icon(Icons.person_add, color: Colors.blue),
              title: Text('New Staff Registration'),
              subtitle: Text('Dr. Johnson pending approval'),
            ),
            ListTile(
              leading: Icon(Icons.report, color: Colors.orange),
              title: Text('Monthly Report Ready'),
              subtitle: Text('January 2024 analytics available'),
            ),
            ListTile(
              leading: Icon(Icons.security, color: Colors.red),
              title: Text('Security Alert'),
              subtitle: Text('Failed login attempts detected'),
            ),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Close')),
        ],
      ),
    );
  }
}

class AdminHomePage extends StatelessWidget {
  const AdminHomePage({super.key});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Welcome Card
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Row(
                children: [
                  const CircleAvatar(
                    radius: 30,
                    child: Icon(Icons.admin_panel_settings, size: 30),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Welcome, Admin!', style: Theme.of(context).textTheme.titleLarge),
                        const Text('System running smoothly'),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 24),

          // System Overview
          Text('System Overview', style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: 16),
          GridView.count(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            crossAxisCount: 2,
            crossAxisSpacing: 16,
            mainAxisSpacing: 16,
            children: [
              _buildOverviewCard(context, 'Total Users', '1,234', Icons.people, Colors.blue),
              _buildOverviewCard(context, 'Active Sessions', '89', Icons.online_prediction, Colors.green),
              _buildOverviewCard(context, 'System Load', '45%', Icons.memory, Colors.orange),
              _buildOverviewCard(context, 'Uptime', '99.9%', Icons.timer, Colors.purple),
            ],
          ),
          const SizedBox(height: 24),

          // Quick Actions
          Text('Quick Actions', style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: 16),
          Expanded(
            child: GridView.count(
              crossAxisCount: 2,
              crossAxisSpacing: 16,
              mainAxisSpacing: 16,
              children: [
                _buildActionCard(context, 'Broadcast Message', Icons.campaign, Colors.blue),
                _buildActionCard(context, 'System Backup', Icons.backup, Colors.green),
                _buildActionCard(context, 'User Management', Icons.manage_accounts, Colors.orange),
                _buildActionCard(context, 'Generate Report', Icons.assessment, Colors.purple),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildOverviewCard(BuildContext context, String title, String value, IconData icon, Color color) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 32, color: color),
            const SizedBox(height: 8),
            Text(value, style: Theme.of(context).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.bold, color: color)),
            Text(title, textAlign: TextAlign.center, style: const TextStyle(fontSize: 12)),
          ],
        ),
      ),
    );
  }

  Widget _buildActionCard(BuildContext context, String title, IconData icon, Color color) {
    return Card(
      child: InkWell(
        onTap: () {},
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, size: 32, color: color),
              const SizedBox(height: 8),
              Text(title, textAlign: TextAlign.center, style: const TextStyle(fontWeight: FontWeight.bold)),
            ],
          ),
        ),
      ),
    );
  }
}

// Placeholder classes for other admin pages
class SystemOverviewPage extends StatefulWidget {
  const SystemOverviewPage({super.key});

  @override
  State<SystemOverviewPage> createState() => _SystemOverviewPageState();
}

class _SystemOverviewPageState extends State<SystemOverviewPage> with TickerProviderStateMixin {
  late TabController _tabController;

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
    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        children: [
          TabBar(
            controller: _tabController,
            tabs: const [
              Tab(text: 'Performance'),
              Tab(text: 'Users'),
              Tab(text: 'Logs'),
              Tab(text: 'Analytics'),
            ],
          ),
          const SizedBox(height: 16),
          Expanded(
            child: TabBarView(
              controller: _tabController,
              children: [
                _buildPerformanceTab(),
                _buildUsersTab(),
                _buildLogsTab(),
                _buildAnalyticsTab(),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPerformanceTab() {
    return SingleChildScrollView(
      child: Column(
        children: [
          // System Health Cards
          GridView.count(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            crossAxisCount: 2,
            crossAxisSpacing: 16,
            mainAxisSpacing: 16,
            children: [
              _buildMetricCard('CPU Usage', '45%', Icons.memory, Colors.blue, 'Normal'),
              _buildMetricCard('RAM Usage', '62%', Icons.storage, Colors.green, 'Good'),
              _buildMetricCard('Disk Space', '78%', Icons.storage, Colors.orange, 'Warning'),
              _buildMetricCard('Network', '1.2 Gbps', Icons.network_check, Colors.purple, 'Excellent'),
            ],
          ),
          const SizedBox(height: 24),

          // Server Status
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Server Status', style: Theme.of(context).textTheme.titleLarge),
                  const SizedBox(height: 16),
                  _buildServerStatusItem('Web Server', 'Running', Colors.green),
                  _buildServerStatusItem('Database Server', 'Running', Colors.green),
                  _buildServerStatusItem('File Server', 'Running', Colors.green),
                  _buildServerStatusItem('Backup Service', 'Running', Colors.green),
                  _buildServerStatusItem('Email Service', 'Warning', Colors.orange),
                ],
              ),
            ),
          ),
          const SizedBox(height: 24),

          // Recent Activities
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Recent System Activities', style: Theme.of(context).textTheme.titleLarge),
                  const SizedBox(height: 16),
                  _buildActivityItem('System backup completed', '2 hours ago', Icons.backup, Colors.green),
                  _buildActivityItem('Database optimization finished', '4 hours ago', Icons.tune, Colors.blue),
                  _buildActivityItem('Security scan completed', '6 hours ago', Icons.security, Colors.purple),
                  _buildActivityItem('User login spike detected', '8 hours ago', Icons.trending_up, Colors.orange),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildUsersTab() {
    return SingleChildScrollView(
      child: Column(
        children: [
          // User Statistics
          GridView.count(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            crossAxisCount: 2,
            crossAxisSpacing: 16,
            mainAxisSpacing: 16,
            children: [
              _buildMetricCard('Total Users', '1,234', Icons.people, Colors.blue, '+5.2%'),
              _buildMetricCard('Active Today', '89', Icons.online_prediction, Colors.green, '+12%'),
              _buildMetricCard('New This Week', '23', Icons.person_add, Colors.purple, '+8%'),
              _buildMetricCard('Suspended', '7', Icons.block, Colors.red, '-2'),
            ],
          ),
          const SizedBox(height: 24),

          // User Breakdown
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('User Breakdown by Role', style: Theme.of(context).textTheme.titleLarge),
                  const SizedBox(height: 16),
                  _buildUserRoleItem('Doctors', 45, Colors.blue),
                  _buildUserRoleItem('Nurses', 78, Colors.green),
                  _buildUserRoleItem('Patients', 1089, Colors.purple),
                  _buildUserRoleItem('Administrators', 12, Colors.orange),
                  _buildUserRoleItem('Staff', 10, Colors.teal),
                ],
              ),
            ),
          ),
          const SizedBox(height: 24),

          // Recent User Activities
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Recent User Activities', style: Theme.of(context).textTheme.titleLarge),
                  const SizedBox(height: 16),
                  _buildUserActivityItem('Dr. Smith logged in', '5 minutes ago', Icons.login, Colors.green),
                  _buildUserActivityItem('New patient registered', '12 minutes ago', Icons.person_add, Colors.blue),
                  _buildUserActivityItem('Nurse Johnson updated records', '18 minutes ago', Icons.edit, Colors.orange),
                  _buildUserActivityItem('Admin performed backup', '25 minutes ago', Icons.backup, Colors.purple),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLogsTab() {
    return SingleChildScrollView(
      child: Column(
        children: [
          // Log Level Filters
          Row(
            children: [
              Expanded(
                child: ElevatedButton.icon(
                  onPressed: () {},
                  icon: const Icon(Icons.info),
                  label: const Text('Info'),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: ElevatedButton.icon(
                  onPressed: () {},
                  icon: const Icon(Icons.warning),
                  label: const Text('Warning'),
                  style: ElevatedButton.styleFrom(backgroundColor: Colors.orange),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: ElevatedButton.icon(
                  onPressed: () {},
                  icon: const Icon(Icons.error),
                  label: const Text('Error'),
                  style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),

          // System Logs
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('System Logs', style: Theme.of(context).textTheme.titleLarge),
                  const SizedBox(height: 16),
                  _buildLogItem('INFO', 'User authentication successful', '2024-01-15 14:30:25', Colors.blue),
                  _buildLogItem('WARNING', 'High memory usage detected', '2024-01-15 14:28:15', Colors.orange),
                  _buildLogItem('INFO', 'Database backup completed', '2024-01-15 14:25:00', Colors.blue),
                  _buildLogItem('ERROR', 'Failed to send email notification', '2024-01-15 14:22:45', Colors.red),
                  _buildLogItem('INFO', 'System health check passed', '2024-01-15 14:20:00', Colors.blue),
                  _buildLogItem('WARNING', 'Disk space running low', '2024-01-15 14:18:30', Colors.orange),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAnalyticsTab() {
    return SingleChildScrollView(
      child: Column(
        children: [
          // Analytics Overview
          GridView.count(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            crossAxisCount: 2,
            crossAxisSpacing: 16,
            mainAxisSpacing: 16,
            children: [
              _buildMetricCard('Daily Logins', '156', Icons.login, Colors.blue, '+12%'),
              _buildMetricCard('API Calls', '2.3K', Icons.api, Colors.green, '+8%'),
              _buildMetricCard('Data Transfer', '45GB', Icons.cloud_upload, Colors.purple, '+15%'),
              _buildMetricCard('Uptime', '99.9%', Icons.timer, Colors.orange, 'Excellent'),
            ],
          ),
          const SizedBox(height: 24),

          // Usage Trends
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Usage Trends (Last 7 Days)', style: Theme.of(context).textTheme.titleLarge),
                  const SizedBox(height: 16),
                  _buildTrendItem('Monday', 145, 200),
                  _buildTrendItem('Tuesday', 167, 200),
                  _buildTrendItem('Wednesday', 189, 200),
                  _buildTrendItem('Thursday', 156, 200),
                  _buildTrendItem('Friday', 178, 200),
                  _buildTrendItem('Saturday', 134, 200),
                  _buildTrendItem('Sunday', 123, 200),
                ],
              ),
            ),
          ),
          const SizedBox(height: 24),

          // Performance Metrics
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Performance Metrics', style: Theme.of(context).textTheme.titleLarge),
                  const SizedBox(height: 16),
                  _buildPerformanceMetric('Average Response Time', '245ms', Colors.green),
                  _buildPerformanceMetric('Database Query Time', '12ms', Colors.blue),
                  _buildPerformanceMetric('Page Load Time', '1.2s', Colors.orange),
                  _buildPerformanceMetric('Error Rate', '0.02%', Colors.green),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMetricCard(String title, String value, IconData icon, Color color, String subtitle) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 32, color: color),
            const SizedBox(height: 8),
            Text(value, style: Theme.of(context).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.bold, color: color)),
            Text(title, textAlign: TextAlign.center, style: const TextStyle(fontSize: 12)),
            const SizedBox(height: 4),
            Text(subtitle, style: TextStyle(fontSize: 10, color: Colors.grey[600])),
          ],
        ),
      ),
    );
  }

  Widget _buildServerStatusItem(String service, String status, Color color) {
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
          const SizedBox(width: 12),
          Expanded(child: Text(service)),
          Text(status, style: TextStyle(color: color, fontWeight: FontWeight.bold)),
        ],
      ),
    );
  }

  Widget _buildActivityItem(String activity, String time, IconData icon, Color color) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          Icon(icon, color: color, size: 20),
          const SizedBox(width: 12),
          Expanded(child: Text(activity)),
          Text(time, style: TextStyle(color: Colors.grey[600], fontSize: 12)),
        ],
      ),
    );
  }

  Widget _buildUserRoleItem(String role, int count, Color color) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          Container(
            width: 16,
            height: 16,
            decoration: BoxDecoration(
              color: color,
              borderRadius: BorderRadius.circular(4),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(child: Text(role)),
          Text('$count', style: const TextStyle(fontWeight: FontWeight.bold)),
        ],
      ),
    );
  }

  Widget _buildUserActivityItem(String activity, String time, IconData icon, Color color) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          Icon(icon, color: color, size: 20),
          const SizedBox(width: 12),
          Expanded(child: Text(activity)),
          Text(time, style: TextStyle(color: Colors.grey[600], fontSize: 12)),
        ],
      ),
    );
  }

  Widget _buildLogItem(String level, String message, String timestamp, Color color) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
            decoration: BoxDecoration(
              color: color.withOpacity(0.2),
              borderRadius: BorderRadius.circular(4),
            ),
            child: Text(level, style: TextStyle(color: color, fontSize: 10, fontWeight: FontWeight.bold)),
          ),
          const SizedBox(width: 8),
          Expanded(child: Text(message, style: const TextStyle(fontSize: 12))),
          Text(timestamp, style: TextStyle(color: Colors.grey[600], fontSize: 10)),
        ],
      ),
    );
  }

  Widget _buildTrendItem(String day, int value, int max) {
    final percentage = value / max;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          SizedBox(width: 80, child: Text(day)),
          Expanded(
            child: LinearProgressIndicator(
              value: percentage,
              backgroundColor: Colors.grey[300],
              valueColor: AlwaysStoppedAnimation<Color>(
                percentage > 0.8 ? Colors.green : percentage > 0.6 ? Colors.orange : Colors.red,
              ),
            ),
          ),
          const SizedBox(width: 8),
          Text('$value'),
        ],
      ),
    );
  }

  Widget _buildPerformanceMetric(String metric, String value, Color color) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          Expanded(child: Text(metric)),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
            decoration: BoxDecoration(
              color: color.withOpacity(0.2),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Text(value, style: TextStyle(color: color, fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );
  }
}

class StaffManagementPage extends StatefulWidget {
  const StaffManagementPage({super.key});

  @override
  State<StaffManagementPage> createState() => _StaffManagementPageState();
}

class _StaffManagementPageState extends State<StaffManagementPage> with TickerProviderStateMixin {
  late TabController _tabController;
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';

  final List<Map<String, dynamic>> _staff = [
    {'name': 'Dr. Sarah Smith', 'role': 'Doctor', 'department': 'Cardiology', 'status': 'Active', 'shift': 'Morning', 'phone': '+1-555-0101'},
    {'name': 'Nurse Johnson', 'role': 'Nurse', 'department': 'Emergency', 'status': 'Active', 'shift': 'Night', 'phone': '+1-555-0102'},
    {'name': 'Dr. Michael Brown', 'role': 'Doctor', 'department': 'Pediatrics', 'status': 'On Leave', 'shift': 'Evening', 'phone': '+1-555-0103'},
    {'name': 'Lisa Davis', 'role': 'Technician', 'department': 'Radiology', 'status': 'Active', 'shift': 'Morning', 'phone': '+1-555-0104'},
    {'name': 'James Wilson', 'role': 'Admin', 'department': 'Administration', 'status': 'Active', 'shift': 'Day', 'phone': '+1-555-0105'},
    {'name': 'Dr. Emily Davis', 'role': 'Doctor', 'department': 'Surgery', 'status': 'In Surgery', 'shift': 'Morning', 'phone': '+1-555-0106'},
    {'name': 'Mark Thompson', 'role': 'Security', 'department': 'Security', 'status': 'Active', 'shift': 'Night', 'phone': '+1-555-0107'},
    {'name': 'Anna Martinez', 'role': 'Nurse', 'department': 'ICU', 'status': 'Active', 'shift': 'Day', 'phone': '+1-555-0108'},
  ];

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 4, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        children: [
          // Search and Add Button
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _searchController,
                  decoration: const InputDecoration(
                    labelText: 'Search staff...',
                    prefixIcon: Icon(Icons.search),
                    border: OutlineInputBorder(),
                  ),
                  onChanged: (value) => setState(() => _searchQuery = value),
                ),
              ),
              const SizedBox(width: 16),
              ElevatedButton.icon(
                onPressed: () => _showAddStaffDialog(context),
                icon: const Icon(Icons.person_add),
                label: const Text('Add Staff'),
              ),
            ],
          ),
          const SizedBox(height: 16),

          // Tabs
          TabBar(
            controller: _tabController,
            tabs: const [
              Tab(text: 'All Staff'),
              Tab(text: 'Doctors'),
              Tab(text: 'Nurses'),
              Tab(text: 'Others'),
            ],
          ),
          const SizedBox(height: 16),

          // Tab Content
          Expanded(
            child: TabBarView(
              controller: _tabController,
              children: [
                _buildStaffList(_staff),
                _buildStaffList(_staff.where((s) => s['role'] == 'Doctor').toList()),
                _buildStaffList(_staff.where((s) => s['role'] == 'Nurse').toList()),
                _buildStaffList(_staff.where((s) => !['Doctor', 'Nurse'].contains(s['role'])).toList()),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStaffList(List<Map<String, dynamic>> staffList) {
    final filteredStaff = _searchQuery.isEmpty
        ? staffList
        : staffList.where((s) => s['name'].toLowerCase().contains(_searchQuery.toLowerCase())).toList();

    return ListView.builder(
      itemCount: filteredStaff.length,
      itemBuilder: (context, index) {
        final staff = filteredStaff[index];
        final statusColor = _getStatusColor(staff['status']);

        return Card(
          margin: const EdgeInsets.only(bottom: 8),
          child: ListTile(
            leading: CircleAvatar(
              backgroundColor: statusColor.withAlpha((255 * 0.2).round()),
              child: Text(staff['name'][0], style: TextStyle(color: statusColor)),
            ),
            title: Text(staff['name']),
            subtitle: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('${staff['role']} • ${staff['department']}'),
                Text('${staff['shift']} Shift • ${staff['phone']}'),
              ],
            ),
            trailing: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Chip(
                  label: Text(staff['status']),
                  backgroundColor: statusColor.withAlpha((255 * 0.2).round()),
                  labelStyle: TextStyle(color: statusColor, fontSize: 12),
                ),
                const Icon(Icons.arrow_forward_ios, size: 16),
              ],
            ),
            onTap: () => _showStaffDetails(context, staff),
          ),
        );
      },
    );
  }

  Color _getStatusColor(String status) {
    switch (status.toLowerCase()) {
      case 'active': return Colors.green;
      case 'on leave': return Colors.orange;
      case 'in surgery': return Colors.blue;
      case 'suspended': return Colors.red;
      default: return Colors.grey;
    }
  }

  void _showStaffDetails(BuildContext context, Map<String, dynamic> staff) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(staff['name']),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildDetailRow('Role', staff['role']),
              _buildDetailRow('Department', staff['department']),
              _buildDetailRow('Status', staff['status']),
              _buildDetailRow('Shift', staff['shift']),
              _buildDetailRow('Phone', staff['phone']),
              _buildDetailRow('Email', '${staff['name'].toLowerCase().replaceAll(' ', '.')}@gerayehealthcare.com'),
              _buildDetailRow('Employee ID', 'EMP${1000 + staff.hashCode % 9000}'),
              _buildDetailRow('Hire Date', '2023-06-15'),
              _buildDetailRow('Last Login', '2 hours ago'),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: ElevatedButton.icon(
                      onPressed: () {
                        Navigator.pop(context);
                        _callStaff(context, staff);
                      },
                      icon: const Icon(Icons.call),
                      label: const Text('Call'),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: ElevatedButton.icon(
                      onPressed: () {
                        Navigator.pop(context);
                        _messageStaff(context, staff);
                      },
                      icon: const Icon(Icons.message),
                      label: const Text('Message'),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  Expanded(
                    child: ElevatedButton.icon(
                      onPressed: () {
                        Navigator.pop(context);
                        _editStaff(context, staff);
                      },
                      icon: const Icon(Icons.edit),
                      label: const Text('Edit'),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: ElevatedButton.icon(
                      onPressed: () {
                        Navigator.pop(context);
                        _viewSchedule(context, staff);
                      },
                      icon: const Icon(Icons.schedule),
                      label: const Text('Schedule'),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Close')),
          if (staff['status'] == 'Active')
            ElevatedButton(
              onPressed: () {
                Navigator.pop(context);
                _suspendStaff(context, staff);
              },
              style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
              child: const Text('Suspend'),
            ),
        ],
      ),
    );
  }

  Widget _buildDetailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 100,
            child: Text(label, style: const TextStyle(fontWeight: FontWeight.bold)),
          ),
          Expanded(child: Text(value)),
        ],
      ),
    );
  }

  void _showAddStaffDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Add New Staff Member'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const TextField(decoration: InputDecoration(labelText: 'Full Name')),
              const SizedBox(height: 16),
              DropdownButtonFormField<String>(
                decoration: const InputDecoration(labelText: 'Role'),
                items: const [
                  DropdownMenuItem(value: 'Doctor', child: Text('Doctor')),
                  DropdownMenuItem(value: 'Nurse', child: Text('Nurse')),
                  DropdownMenuItem(value: 'Technician', child: Text('Technician')),
                  DropdownMenuItem(value: 'Admin', child: Text('Admin')),
                  DropdownMenuItem(value: 'Security', child: Text('Security')),
                ],
                onChanged: (value) {},
              ),
              const SizedBox(height: 16),
              DropdownButtonFormField<String>(
                decoration: const InputDecoration(labelText: 'Department'),
                items: const [
                  DropdownMenuItem(value: 'Cardiology', child: Text('Cardiology')),
                  DropdownMenuItem(value: 'Emergency', child: Text('Emergency')),
                  DropdownMenuItem(value: 'Pediatrics', child: Text('Pediatrics')),
                  DropdownMenuItem(value: 'Surgery', child: Text('Surgery')),
                  DropdownMenuItem(value: 'ICU', child: Text('ICU')),
                  DropdownMenuItem(value: 'Radiology', child: Text('Radiology')),
                ],
                onChanged: (value) {},
              ),
              const SizedBox(height: 16),
              const TextField(decoration: InputDecoration(labelText: 'Phone Number')),
              const SizedBox(height: 16),
              const TextField(decoration: InputDecoration(labelText: 'Email')),
              const SizedBox(height: 16),
              DropdownButtonFormField<String>(
                decoration: const InputDecoration(labelText: 'Shift'),
                items: const [
                  DropdownMenuItem(value: 'Morning', child: Text('Morning (6 AM - 2 PM)')),
                  DropdownMenuItem(value: 'Evening', child: Text('Evening (2 PM - 10 PM)')),
                  DropdownMenuItem(value: 'Night', child: Text('Night (10 PM - 6 AM)')),
                  DropdownMenuItem(value: 'Day', child: Text('Day (8 AM - 6 PM)')),
                ],
                onChanged: (value) {},
              ),
            ],
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Staff member added successfully')),
              );
            },
            child: const Text('Add Staff'),
          ),
        ],
      ),
    );
  }

  void _callStaff(BuildContext context, Map<String, dynamic> staff) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Call ${staff['name']}'),
        content: Text('Calling ${staff['phone']}...'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text('Calling ${staff['name']}...')),
              );
            },
            child: const Text('Call'),
          ),
        ],
      ),
    );
  }

  void _messageStaff(BuildContext context, Map<String, dynamic> staff) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Message ${staff['name']}'),
        content: const TextField(
          decoration: InputDecoration(
            labelText: 'Type your message...',
            border: OutlineInputBorder(),
          ),
          maxLines: 4,
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text('Message sent to ${staff['name']}')),
              );
            },
            child: const Text('Send'),
          ),
        ],
      ),
    );
  }

  void _editStaff(BuildContext context, Map<String, dynamic> staff) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Edit ${staff['name']}'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                decoration: const InputDecoration(labelText: 'Full Name'),
                controller: TextEditingController(text: staff['name']),
              ),
              const SizedBox(height: 16),
              TextField(
                decoration: const InputDecoration(labelText: 'Phone'),
                controller: TextEditingController(text: staff['phone']),
              ),
              const SizedBox(height: 16),
              DropdownButtonFormField<String>(
                decoration: const InputDecoration(labelText: 'Status'),
                initialValue: staff['status'],
                items: const [
                  DropdownMenuItem(value: 'Active', child: Text('Active')),
                  DropdownMenuItem(value: 'On Leave', child: Text('On Leave')),
                  DropdownMenuItem(value: 'Suspended', child: Text('Suspended')),
                ],
                onChanged: (value) {},
              ),
              const SizedBox(height: 16),
              DropdownButtonFormField<String>(
                decoration: const InputDecoration(labelText: 'Shift'),
                initialValue: staff['shift'],
                items: const [
                  DropdownMenuItem(value: 'Morning', child: Text('Morning')),
                  DropdownMenuItem(value: 'Evening', child: Text('Evening')),
                  DropdownMenuItem(value: 'Night', child: Text('Night')),
                  DropdownMenuItem(value: 'Day', child: Text('Day')),
                ],
                onChanged: (value) {},
              ),
            ],
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text('${staff['name']} updated successfully')),
              );
            },
            child: const Text('Save'),
          ),
        ],
      ),
    );
  }

  void _viewSchedule(BuildContext context, Map<String, dynamic> staff) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('${staff['name']} - Schedule'),
        content: SizedBox(
          width: double.maxFinite,
          child: ListView(
            shrinkWrap: true,
            children: [
              _buildScheduleItem('Monday', '8:00 AM - 6:00 PM', 'Cardiology Ward'),
              _buildScheduleItem('Tuesday', '8:00 AM - 6:00 PM', 'Emergency Room'),
              _buildScheduleItem('Wednesday', 'Off', ''),
              _buildScheduleItem('Thursday', '8:00 AM - 6:00 PM', 'Cardiology Ward'),
              _buildScheduleItem('Friday', '8:00 AM - 4:00 PM', 'Cardiology Ward'),
              _buildScheduleItem('Saturday', 'On Call', 'Emergency'),
              _buildScheduleItem('Sunday', 'Off', ''),
            ],
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Close')),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              _editSchedule(context, staff);
            },
            child: const Text('Edit Schedule'),
          ),
        ],
      ),
    );
  }

  Widget _buildScheduleItem(String day, String time, String location) {
    return Card(
      margin: const EdgeInsets.only(bottom: 4),
      child: ListTile(
        title: Text(day),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(time),
            if (location.isNotEmpty) Text(location, style: const TextStyle(fontSize: 12)),
          ],
        ),
        trailing: time == 'Off' ? const Icon(Icons.free_breakfast) : const Icon(Icons.work),
      ),
    );
  }

  void _editSchedule(BuildContext context, Map<String, dynamic> staff) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Edit Schedule - ${staff['name']}'),
        content: const Text('Schedule editing interface would be implemented here with time pickers and location selectors.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Schedule updated successfully')),
              );
            },
            child: const Text('Save Schedule'),
          ),
        ],
      ),
    );
  }

  void _suspendStaff(BuildContext context, Map<String, dynamic> staff) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Suspend ${staff['name']}'),
        content: const Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('Are you sure you want to suspend this staff member?'),
            SizedBox(height: 16),
            TextField(
              decoration: InputDecoration(
                labelText: 'Reason for suspension',
                border: OutlineInputBorder(),
              ),
              maxLines: 3,
            ),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              setState(() {
                staff['status'] = 'Suspended';
              });
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text('${staff['name']} has been suspended')),
              );
            },
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            child: const Text('Suspend'),
          ),
        ],
      ),
    );
  }
}

class AdminMessagesPage extends StatelessWidget {
  const AdminMessagesPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        children: [
          // Search bar
          TextField(
            decoration: const InputDecoration(
              labelText: 'Search conversations...',
              prefixIcon: Icon(Icons.search),
              border: OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 16),
          Expanded(
            child: ListView(
              children: [
                _buildMessageItem(context, 'Dr. Sarah Smith', 'Patient John needs immediate attention', '5 min ago', true),
                _buildMessageItem(context, 'Nurse Johnson', 'Emergency in Room 205', '10 min ago', true),
                _buildMessageItem(context, 'Dr. Brown', 'Surgery scheduled for tomorrow', '1 hour ago', false),
                _buildMessageItem(context, 'IT Support', 'System maintenance completed', '2 hours ago', false),
                _buildMessageItem(context, 'HR Department', 'New staff orientation next week', '1 day ago', false),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMessageItem(BuildContext context, String sender, String message, String time, bool unread) {
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: unread ? Theme.of(context).colorScheme.primary : Colors.grey,
          child: Text(sender[0]),
        ),
        title: Text(
          sender,
          style: TextStyle(fontWeight: unread ? FontWeight.bold : FontWeight.normal),
        ),
        subtitle: Text(
          message,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(fontWeight: unread ? FontWeight.w500 : FontWeight.normal),
        ),
        trailing: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(time, style: const TextStyle(fontSize: 12)),
            if (unread) ...[
              const SizedBox(height: 4),
              Container(
                width: 8,
                height: 8,
                decoration: BoxDecoration(
                  color: Theme.of(context).colorScheme.primary,
                  shape: BoxShape.circle,
                ),
              ),
            ],
          ],
        ),
        onTap: () => _openAdminChat(context, sender),
      ),
    );
  }

  void _openAdminChat(BuildContext context, String sender) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => AdminChatPage(sender: sender),
      ),
    );
  }
}

class AdminChatPage extends StatefulWidget {
  final String sender;

  const AdminChatPage({super.key, required this.sender});

  @override
  State<AdminChatPage> createState() => _AdminChatPageState();
}

class _AdminChatPageState extends State<AdminChatPage> {
  final TextEditingController _messageController = TextEditingController();
  final List<Map<String, dynamic>> _messages = [
    {'text': 'We have an emergency situation in Room 205', 'isMe': false, 'time': '10:30 AM'},
    {'text': 'I\'m on my way. What\'s the patient\'s condition?', 'isMe': true, 'time': '10:32 AM'},
    {'text': 'Patient is stable now. Dr. Smith is handling it.', 'isMe': false, 'time': '10:35 AM'},
    {'text': 'Good. Please keep me updated.', 'isMe': true, 'time': '10:36 AM'},
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.sender),
        actions: [
          IconButton(onPressed: () {}, icon: const Icon(Icons.videocam)),
          IconButton(onPressed: () {}, icon: const Icon(Icons.call)),
        ],
      ),
      body: Column(
        children: [
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: _messages.length,
              itemBuilder: (context, index) {
                final message = _messages[index];
                return _buildMessageBubble(message);
              },
            ),
          ),
          _buildMessageInput(),
        ],
      ),
    );
  }

  Widget _buildMessageBubble(Map<String, dynamic> message) {
    final isMe = message['isMe'] as bool;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 8.0, vertical: 4.0),
      child: Align(
        alignment: isMe ? Alignment.centerRight : Alignment.centerLeft,
        child: Container(
          constraints: BoxConstraints(
            maxWidth: MediaQuery.of(context).size.width * 0.75,
          ),
          margin: const EdgeInsets.only(bottom: 8),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          decoration: BoxDecoration(
            color: isMe ? Theme.of(context).colorScheme.primary : Colors.grey[300],
            borderRadius: BorderRadius.only(
              topLeft: const Radius.circular(20),
              topRight: const Radius.circular(20),
              bottomLeft: isMe ? const Radius.circular(20) : const Radius.circular(4),
              bottomRight: isMe ? const Radius.circular(4) : const Radius.circular(20),
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withAlpha((255 * 0.1).round()),
                blurRadius: 4,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                message['text'],
                style: TextStyle(
                  color: isMe ? Colors.white : Colors.black87,
                  fontSize: 16,
                ),
                softWrap: true,
              ),
              const SizedBox(height: 6),
              Text(
                message['time'],
                style: TextStyle(
                  fontSize: 12,
                  color: isMe ? Colors.white70 : Colors.grey[600],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildMessageInput() {
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        border: Border(
          top: BorderSide(
            color: Colors.grey.withAlpha((255 * 0.3).round()),
            width: 1,
          ),
        ),
        boxShadow: [
          BoxShadow(
            color: Theme.of(context).colorScheme.surfaceContainerHighest.withAlpha((255 * 0.05).round()),
            blurRadius: 8,
            offset: const Offset(0, -2),
          ),
        ],
      ),
      child: SafeArea(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Expanded(
              child: Container(
                constraints: const BoxConstraints(
                  minHeight: 40,
                  maxHeight: 120,
                ),
                child: TextField(
                  controller: _messageController,
                  maxLines: null,
                  textInputAction: TextInputAction.newline,
                  decoration: InputDecoration(
                    hintText: 'Type a message...',
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(24),
                      borderSide: BorderSide(color: Colors.grey.withAlpha((255 * 0.3).round())),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(24),
                      borderSide: BorderSide(color: Colors.grey.withAlpha((255 * 0.3).round())),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(24),
                      borderSide: BorderSide(color: Theme.of(context).colorScheme.primary),
                    ),
                    contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                    filled: true,
                    fillColor: Colors.grey.withAlpha((255 * 0.1).round()),
                  ),
                ),
              ),
            ),
            const SizedBox(width: 12),
            Container(
              height: 48,
              width: 48,
              decoration: BoxDecoration(
                color: Theme.of(context).colorScheme.primary,
                borderRadius: BorderRadius.circular(24),
                boxShadow: [
                  BoxShadow(
                    color: Theme.of(context).colorScheme.primary.withAlpha((255 * 0.3).round()),
                    blurRadius: 8,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: IconButton(
                onPressed: _sendMessage,
                icon: const Icon(Icons.send, color: Colors.white),
                iconSize: 20,
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _sendMessage() {
    if (_messageController.text.trim().isNotEmpty) {
      setState(() {
        _messages.add({
          'text': _messageController.text.trim(),
          'isMe': true,
          'time': 'Now',
        });
      });
      _messageController.clear();
    }
  }
}

class AdminSettingsPage extends StatelessWidget {
  const AdminSettingsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: ListView(
        children: [
          // System Settings
          _buildSettingsSection(context, 'System Settings', [
            ListTile(
              leading: const Icon(Icons.backup),
              title: const Text('Backup & Restore'),
              subtitle: const Text('Manage system backups'),
              trailing: const Icon(Icons.arrow_forward_ios),
              onTap: () => _showBackupDialog(context),
            ),
            ListTile(
              leading: const Icon(Icons.update),
              title: const Text('System Updates'),
              subtitle: const Text('Check for updates'),
              trailing: const Icon(Icons.arrow_forward_ios),
              onTap: () => _showUpdateDialog(context),
            ),
            ListTile(
              leading: const Icon(Icons.storage),
              title: const Text('Storage Management'),
              subtitle: const Text('Manage system storage'),
              trailing: const Icon(Icons.arrow_forward_ios),
              onTap: () => _showStorageDialog(context),
            ),
          ]),
          const SizedBox(height: 16),

          // User Management
          _buildSettingsSection(context, 'User Management', [
            ListTile(
              leading: const Icon(Icons.group_add),
              title: const Text('Add New User'),
              subtitle: const Text('Create new user accounts'),
              trailing: const Icon(Icons.arrow_forward_ios),
              onTap: () => _showAddUserDialog(context),
            ),
            ListTile(
              leading: const Icon(Icons.manage_accounts),
              title: const Text('Manage Permissions'),
              subtitle: const Text('Set user roles and permissions'),
              trailing: const Icon(Icons.arrow_forward_ios),
              onTap: () => _showPermissionsDialog(context),
            ),
            ListTile(
              leading: const Icon(Icons.block),
              title: const Text('Suspended Users'),
              subtitle: const Text('View and manage suspended accounts'),
              trailing: const Icon(Icons.arrow_forward_ios),
              onTap: () => _showSuspendedUsersDialog(context),
            ),
          ]),
          const SizedBox(height: 16),

          // Security Settings
          _buildSettingsSection(context, 'Security Settings', [
            SwitchListTile(
              secondary: const Icon(Icons.security),
              title: const Text('Two-Factor Authentication'),
              subtitle: const Text('Require 2FA for all users'),
              value: true,
              onChanged: (value) => _showSecurityDialog(context, '2FA', value),
            ),
            SwitchListTile(
              secondary: const Icon(Icons.lock),
              title: const Text('Password Policy'),
              subtitle: const Text('Enforce strong passwords'),
              value: true,
              onChanged: (value) => _showSecurityDialog(context, 'Password Policy', value),
            ),
            ListTile(
              leading: const Icon(Icons.vpn_key),
              title: const Text('API Keys'),
              subtitle: const Text('Manage API access keys'),
              trailing: const Icon(Icons.arrow_forward_ios),
              onTap: () => _showAPIKeysDialog(context),
            ),
          ]),
          const SizedBox(height: 16),

          // Notification Settings
          _buildSettingsSection(context, 'Notification Settings', [
            SwitchListTile(
              secondary: const Icon(Icons.email),
              title: const Text('Email Notifications'),
              subtitle: const Text('Send system alerts via email'),
              value: true,
              onChanged: (value) {},
            ),
            SwitchListTile(
              secondary: const Icon(Icons.sms),
              title: const Text('SMS Alerts'),
              subtitle: const Text('Send critical alerts via SMS'),
              value: false,
              onChanged: (value) {},
            ),
            ListTile(
              leading: const Icon(Icons.schedule),
              title: const Text('Notification Schedule'),
              subtitle: const Text('Set quiet hours and schedules'),
              trailing: const Icon(Icons.arrow_forward_ios),
              onTap: () => _showScheduleDialog(context),
            ),
          ]),
          const SizedBox(height: 16),

          // System Information
          _buildSettingsSection(context, 'System Information', [
            ListTile(
              leading: const Icon(Icons.info),
              title: const Text('System Version'),
              subtitle: const Text('v2.1.0 (Build 2024.01.15)'),
              trailing: const Icon(Icons.copy),
              onTap: () => _copyToClipboard(context, 'v2.1.0 (Build 2024.01.15)'),
            ),
            ListTile(
              leading: const Icon(Icons.memory),
              title: const Text('System Resources'),
              subtitle: const Text('CPU: 45% | RAM: 62% | Storage: 78%'),
              trailing: const Icon(Icons.arrow_forward_ios),
              onTap: () => _showResourcesDialog(context),
            ),
            ListTile(
              leading: const Icon(Icons.bug_report),
              title: const Text('Generate Debug Report'),
              subtitle: const Text('Create system diagnostic report'),
              trailing: const Icon(Icons.arrow_forward_ios),
              onTap: () => _generateDebugReport(context),
            ),
          ]),
          const SizedBox(height: 32),

          // Danger Zone
          Card(
            color: Colors.red.withAlpha((255 * 0.1).round()),
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Danger Zone',
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      color: Colors.red,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 16),
                  ListTile(
                    leading: const Icon(Icons.restart_alt, color: Colors.orange),
                    title: const Text('Restart System'),
                    subtitle: const Text('Restart all system services'),
                    trailing: const Icon(Icons.arrow_forward_ios),
                    onTap: () => _showRestartDialog(context),
                  ),
                  ListTile(
                    leading: const Icon(Icons.restore, color: Colors.red),
                    title: const Text('Factory Reset'),
                    subtitle: const Text('Reset system to default settings'),
                    trailing: const Icon(Icons.arrow_forward_ios),
                    onTap: () => _showFactoryResetDialog(context),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSettingsSection(BuildContext context, String title, List<Widget> items) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 16),
            ...items,
          ],
        ),
      ),
    );
  }

  void _showBackupDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Backup & Restore'),
        content: const Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: Icon(Icons.backup),
              title: Text('Create Backup'),
              subtitle: Text('Last backup: 2 hours ago'),
            ),
            ListTile(
              leading: Icon(Icons.restore),
              title: Text('Restore from Backup'),
              subtitle: Text('Select backup to restore'),
            ),
            ListTile(
              leading: Icon(Icons.schedule),
              title: Text('Automatic Backups'),
              subtitle: Text('Daily at 2:00 AM'),
            ),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Close')),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Backup created successfully')),
              );
            },
            child: const Text('Create Backup'),
          ),
        ],
      ),
    );
  }

  void _showUpdateDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('System Updates'),
        content: const Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: Icon(Icons.check_circle, color: Colors.green),
              title: Text('System is up to date'),
              subtitle: Text('Version 2.1.0'),
            ),
            ListTile(
              leading: Icon(Icons.info),
              title: Text('Next Update'),
              subtitle: Text('Version 2.2.0 - Expected Feb 2024'),
            ),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Close')),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Checking for updates...')),
              );
            },
            child: const Text('Check Updates'),
          ),
        ],
      ),
    );
  }

  void _showStorageDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Storage Management'),
        content: const Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: Icon(Icons.storage),
              title: Text('Total Storage'),
              subtitle: Text('1TB (780GB used, 220GB free)'),
            ),
            ListTile(
              leading: Icon(Icons.folder),
              title: Text('Database'),
              subtitle: Text('450GB'),
            ),
            ListTile(
              leading: Icon(Icons.image),
              title: Text('Media Files'),
              subtitle: Text('280GB'),
            ),
            ListTile(
              leading: Icon(Icons.backup),
              title: Text('Backups'),
              subtitle: Text('50GB'),
            ),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Close')),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Storage cleanup initiated')),
              );
            },
            child: const Text('Clean Up'),
          ),
        ],
      ),
    );
  }

  void _showAddUserDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Add New User'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(decoration: InputDecoration(labelText: 'Full Name')),
            SizedBox(height: 16),
            TextField(decoration: InputDecoration(labelText: 'Email')),
            SizedBox(height: 16),
            TextField(decoration: InputDecoration(labelText: 'Phone')),
            SizedBox(height: 16),
            DropdownButtonFormField<String>(
              decoration: InputDecoration(labelText: 'Role'),
              items: [
                DropdownMenuItem(value: 'doctor', child: Text('Doctor')),
                DropdownMenuItem(value: 'nurse', child: Text('Nurse')),
                DropdownMenuItem(value: 'admin', child: Text('Admin')),
                DropdownMenuItem(value: 'staff', child: Text('Staff')),
              ],
              onChanged: (String? value) {},
            ),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('User created successfully')),
              );
            },
            child: const Text('Create User'),
          ),
        ],
      ),
    );
  }

  void _showPermissionsDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Manage Permissions'),
        content: SizedBox(
          width: double.maxFinite,
          child: ListView(
            shrinkWrap: true,
            children: [
              CheckboxListTile(
                title: const Text('View Patient Records'),
                value: true,
                onChanged: (value) {},
              ),
              CheckboxListTile(
                title: const Text('Edit Patient Records'),
                value: true,
                onChanged: (value) {},
              ),
              CheckboxListTile(
                title: const Text('Delete Records'),
                value: false,
                onChanged: (value) {},
              ),
              CheckboxListTile(
                title: const Text('Manage Users'),
                value: false,
                onChanged: (value) {},
              ),
              CheckboxListTile(
                title: const Text('System Administration'),
                value: false,
                onChanged: (value) {},
              ),
            ],
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
          ElevatedButton(onPressed: () => Navigator.pop(context), child: const Text('Save')),
        ],
      ),
    );
  }

  void _showSuspendedUsersDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Suspended Users'),
        content: const Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: CircleAvatar(child: Text('JD')),
              title: Text('John Doe'),
              subtitle: Text('Suspended: Policy violation'),
              trailing: Icon(Icons.restore),
            ),
            ListTile(
              leading: CircleAvatar(child: Text('MS')),
              title: Text('Mary Smith'),
              subtitle: Text('Suspended: Inactive account'),
              trailing: Icon(Icons.restore),
            ),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Close')),
        ],
      ),
    );
  }

  void _showSecurityDialog(BuildContext context, String setting, bool value) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('$setting Settings'),
        content: Text('Are you sure you want to ${value ? 'enable' : 'disable'} $setting?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text('$setting ${value ? 'enabled' : 'disabled'}')),
              );
            },
            child: const Text('Confirm'),
          ),
        ],
      ),
    );
  }

  void _showAPIKeysDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('API Keys'),
        content: const Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: Icon(Icons.key),
              title: Text('Mobile App API'),
              subtitle: Text('Active - Last used: 2 hours ago'),
              trailing: Icon(Icons.copy),
            ),
            ListTile(
              leading: Icon(Icons.key),
              title: Text('Web Portal API'),
              subtitle: Text('Active - Last used: 5 minutes ago'),
              trailing: Icon(Icons.copy),
            ),
            ListTile(
              leading: Icon(Icons.key),
              title: Text('Third Party Integration'),
              subtitle: Text('Inactive'),
              trailing: Icon(Icons.add),
            ),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Close')),
          ElevatedButton(onPressed: () => Navigator.pop(context), child: const Text('Generate New')),
        ],
      ),
    );
  }

  void _showScheduleDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Notification Schedule'),
        content: const Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: Icon(Icons.bedtime),
              title: Text('Quiet Hours'),
              subtitle: Text('10:00 PM - 6:00 AM'),
            ),
            ListTile(
              leading: Icon(Icons.priority_high),
              title: Text('Emergency Override'),
              subtitle: Text('Always send critical alerts'),
            ),
            ListTile(
              leading: Icon(Icons.schedule),
              title: Text('Business Hours'),
              subtitle: Text('8:00 AM - 6:00 PM'),
            ),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
          ElevatedButton(onPressed: () => Navigator.pop(context), child: const Text('Save')),
        ],
      ),
    );
  }

  void _copyToClipboard(BuildContext context, String text) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Copied to clipboard: $text')),
    );
  }

  void _showResourcesDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('System Resources'),
        content: const Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: Icon(Icons.memory),
              title: Text('CPU Usage'),
              subtitle: Text('45% (4 cores)'),
            ),
            ListTile(
              leading: Icon(Icons.storage),
              title: Text('RAM Usage'),
              subtitle: Text('62% (16GB total)'),
            ),
            ListTile(
              leading: Icon(Icons.storage),
              title: Text('Disk Usage'),
              subtitle: Text('78% (1TB total)'),
            ),
            ListTile(
              leading: Icon(Icons.network_check),
              title: Text('Network'),
              subtitle: Text('1.2 Gbps (Active)'),
            ),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Close')),
        ],
      ),
    );
  }

  void _generateDebugReport(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Generate Debug Report'),
        content: const Text('This will create a comprehensive system diagnostic report. Continue?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Debug report generated successfully')),
              );
            },
            child: const Text('Generate'),
          ),
        ],
      ),
    );
  }

  void _showRestartDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Restart System'),
        content: const Text('This will restart all system services. Users will be temporarily disconnected. Continue?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('System restart initiated')),
              );
            },
            style: ElevatedButton.styleFrom(backgroundColor: Colors.orange),
            child: const Text('Restart'),
          ),
        ],
      ),
    );
  }

  void _showFactoryResetDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Factory Reset'),
        content: const Text('WARNING: This will permanently delete all data and reset the system to factory defaults. This action cannot be undone!'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Factory reset requires additional confirmation')),
              );
            },
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            child: const Text('Reset'),
          ),
        ],
      ),
    );
  }
}
