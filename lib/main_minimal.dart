import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

void main() {
  runApp(const ProviderScope(child: GerayeHealthcareApp()));
}

class GerayeHealthcareApp extends StatelessWidget {
  const GerayeHealthcareApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Geraye Healthcare',
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF2E7D32), // Healthcare green
          brightness: Brightness.light,
        ),
      ),
      darkTheme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF2E7D32),
          brightness: Brightness.dark,
        ),
      ),
      themeMode: ThemeMode.system,
      debugShowCheckedModeBanner: false,
      home: const HomePage(),
    );
  }
}

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  int _currentIndex = 0;

  final List<Widget> _pages = [
    const DashboardPage(),
    const PatientsPage(),
    const VisitsPage(),
    const StaffPage(),
    const AnalyticsPage(),
    const InventoryPage(),
    const InsurancePage(),
    const MarketingPage(),
    const EmergencyPage(),
    const SettingsPage(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Geraye Healthcare'),
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
      ),
      body: IndexedStack(
        index: _currentIndex,
        children: _pages,
      ),
      bottomNavigationBar: _buildBottomNavigation(),
    );
  }

  Widget _buildBottomNavigation() {
    final theme = Theme.of(context);

    // For mobile, show scrollable navigation with all items
    return Container(
      height: 80,
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        boxShadow: [
          BoxShadow(
            color: theme.colorScheme.shadow.withOpacity(0.1),
            blurRadius: 4,
            offset: const Offset(0, -2),
          ),
        ],
      ),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Row(
          children: [
            _buildNavItem(0, Icons.dashboard, 'Dashboard'),
            _buildNavItem(1, Icons.people, 'Patients'),
            _buildNavItem(2, Icons.medical_services, 'Visits'),
            _buildNavItem(3, Icons.group, 'Staff'),
            _buildNavItem(4, Icons.analytics, 'Analytics'),
            _buildNavItem(5, Icons.inventory, 'Inventory'),
            _buildNavItem(6, Icons.health_and_safety, 'Insurance'),
            _buildNavItem(7, Icons.campaign, 'Marketing'),
            _buildNavItem(8, Icons.emergency, 'Emergency'),
            _buildNavItem(9, Icons.settings, 'Settings'),
          ],
        ),
      ),
    );
  }

  Widget _buildNavItem(int index, IconData icon, String label) {
    final theme = Theme.of(context);
    final isSelected = index == _currentIndex;

    return InkWell(
      onTap: () => setState(() => _currentIndex = index),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              icon,
              color: isSelected
                  ? theme.colorScheme.primary
                  : theme.colorScheme.onSurface.withOpacity(0.6),
            ),
            const SizedBox(height: 4),
            Text(
              label,
              style: TextStyle(
                fontSize: 12,
                color: isSelected
                    ? theme.colorScheme.primary
                    : theme.colorScheme.onSurface.withOpacity(0.6),
                fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class DashboardPage extends StatelessWidget {
  const DashboardPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Dashboard',
            style: Theme.of(context).textTheme.headlineMedium,
          ),
          const SizedBox(height: 20),
          Expanded(
            child: GridView.count(
              crossAxisCount: 2,
              crossAxisSpacing: 16,
              mainAxisSpacing: 16,
              children: [
                _buildDashboardCard(
                  context,
                  'Total Patients',
                  '1,234',
                  Icons.people,
                  Colors.blue,
                ),
                _buildDashboardCard(
                  context,
                  'Today\'s Visits',
                  '56',
                  Icons.medical_services,
                  Colors.green,
                ),
                _buildDashboardCard(
                  context,
                  'Active Staff',
                  '23',
                  Icons.group,
                  Colors.orange,
                ),
                _buildDashboardCard(
                  context,
                  'Revenue',
                  '\$12,345',
                  Icons.attach_money,
                  Colors.purple,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDashboardCard(
    BuildContext context,
    String title,
    String value,
    IconData icon,
    Color color,
  ) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 48, color: color),
            const SizedBox(height: 8),
            Text(
              value,
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                fontWeight: FontWeight.bold,
                color: color,
              ),
            ),
            Text(
              title,
              style: Theme.of(context).textTheme.bodyMedium,
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}

class PatientsPage extends StatefulWidget {
  const PatientsPage({super.key});

  @override
  State<PatientsPage> createState() => _PatientsPageState();
}

class _PatientsPageState extends State<PatientsPage> {
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';

  final List<Map<String, dynamic>> _patients = [
    {'name': 'John Doe', 'id': '1001', 'age': 45, 'condition': 'Hypertension', 'status': 'Active'},
    {'name': 'Jane Smith', 'id': '1002', 'age': 32, 'condition': 'Diabetes', 'status': 'Active'},
    {'name': 'Bob Johnson', 'id': '1003', 'age': 67, 'condition': 'Heart Disease', 'status': 'Critical'},
    {'name': 'Alice Brown', 'id': '1004', 'age': 28, 'condition': 'Pregnancy', 'status': 'Active'},
    {'name': 'Charlie Wilson', 'id': '1005', 'age': 55, 'condition': 'Arthritis', 'status': 'Stable'},
    {'name': 'Diana Davis', 'id': '1006', 'age': 41, 'condition': 'Asthma', 'status': 'Active'},
    {'name': 'Edward Miller', 'id': '1007', 'age': 73, 'condition': 'COPD', 'status': 'Critical'},
    {'name': 'Fiona Garcia', 'id': '1008', 'age': 29, 'condition': 'Migraine', 'status': 'Active'},
  ];

  List<Map<String, dynamic>> get _filteredPatients {
    if (_searchQuery.isEmpty) return _patients;
    return _patients.where((patient) =>
      patient['name'].toLowerCase().contains(_searchQuery.toLowerCase()) ||
      patient['id'].contains(_searchQuery) ||
      patient['condition'].toLowerCase().contains(_searchQuery.toLowerCase())
    ).toList();
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('Patients', style: Theme.of(context).textTheme.headlineMedium),
              ElevatedButton.icon(
                onPressed: () => _showAddPatientDialog(context),
                icon: const Icon(Icons.add),
                label: const Text('Add Patient'),
              ),
            ],
          ),
          const SizedBox(height: 16),
          TextField(
            controller: _searchController,
            decoration: const InputDecoration(
              labelText: 'Search patients...',
              prefixIcon: Icon(Icons.search),
              border: OutlineInputBorder(),
            ),
            onChanged: (value) => setState(() => _searchQuery = value),
          ),
          const SizedBox(height: 16),
          Expanded(
            child: ListView.builder(
              itemCount: _filteredPatients.length,
              itemBuilder: (context, index) {
                final patient = _filteredPatients[index];
                final statusColor = _getStatusColor(patient['status']);

                return Card(
                  margin: const EdgeInsets.only(bottom: 8),
                  child: ListTile(
                    leading: CircleAvatar(
                      backgroundColor: statusColor.withOpacity(0.2),
                      child: Text(patient['name'][0], style: TextStyle(color: statusColor)),
                    ),
                    title: Text(patient['name']),
                    subtitle: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('ID: ${patient['id']} • Age: ${patient['age']}'),
                        Text('Condition: ${patient['condition']}'),
                      ],
                    ),
                    trailing: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Chip(
                          label: Text(patient['status']),
                          backgroundColor: statusColor.withOpacity(0.2),
                          labelStyle: TextStyle(color: statusColor, fontSize: 12),
                        ),
                        const Icon(Icons.arrow_forward_ios, size: 16),
                      ],
                    ),
                    onTap: () => _showPatientDetails(context, patient),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Color _getStatusColor(String status) {
    switch (status.toLowerCase()) {
      case 'critical': return Colors.red;
      case 'active': return Colors.green;
      case 'stable': return Colors.blue;
      default: return Colors.grey;
    }
  }

  void _showAddPatientDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Add New Patient'),
        content: const SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(decoration: InputDecoration(labelText: 'Full Name')),
              SizedBox(height: 16),
              TextField(decoration: InputDecoration(labelText: 'Age')),
              SizedBox(height: 16),
              TextField(decoration: InputDecoration(labelText: 'Phone Number')),
              SizedBox(height: 16),
              TextField(decoration: InputDecoration(labelText: 'Email')),
              SizedBox(height: 16),
              TextField(decoration: InputDecoration(labelText: 'Medical Condition')),
              SizedBox(height: 16),
              TextField(decoration: InputDecoration(labelText: 'Emergency Contact')),
            ],
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Patient added successfully')),
              );
            },
            child: const Text('Add Patient'),
          ),
        ],
      ),
    );
  }

  void _showPatientDetails(BuildContext context, Map<String, dynamic> patient) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(patient['name']),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildDetailRow('Patient ID', patient['id']),
              _buildDetailRow('Age', '${patient['age']} years'),
              _buildDetailRow('Condition', patient['condition']),
              _buildDetailRow('Status', patient['status']),
              _buildDetailRow('Phone', '+1 (555) 123-4567'),
              _buildDetailRow('Email', '${patient['name'].toLowerCase().replaceAll(' ', '.')}@email.com'),
              _buildDetailRow('Last Visit', '2 days ago'),
              _buildDetailRow('Next Appointment', 'Tomorrow 2:00 PM'),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: ElevatedButton.icon(
                      onPressed: () {
                        Navigator.pop(context);
                        _scheduleAppointment(context, patient);
                      },
                      icon: const Icon(Icons.calendar_today),
                      label: const Text('Schedule'),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: ElevatedButton.icon(
                      onPressed: () {
                        Navigator.pop(context);
                        _viewMedicalHistory(context, patient);
                      },
                      icon: const Icon(Icons.history),
                      label: const Text('History'),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Close')),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              _editPatient(context, patient);
            },
            child: const Text('Edit'),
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

  void _scheduleAppointment(BuildContext context, Map<String, dynamic> patient) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Schedule Appointment for ${patient['name']}'),
        content: const Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(decoration: InputDecoration(labelText: 'Date', suffixIcon: Icon(Icons.calendar_today))),
            SizedBox(height: 16),
            TextField(decoration: InputDecoration(labelText: 'Time', suffixIcon: Icon(Icons.access_time))),
            SizedBox(height: 16),
            TextField(decoration: InputDecoration(labelText: 'Doctor')),
            SizedBox(height: 16),
            TextField(decoration: InputDecoration(labelText: 'Reason for visit')),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Appointment scheduled successfully')),
              );
            },
            child: const Text('Schedule'),
          ),
        ],
      ),
    );
  }

  void _viewMedicalHistory(BuildContext context, Map<String, dynamic> patient) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('${patient['name']} - Medical History'),
        content: SizedBox(
          width: double.maxFinite,
          child: ListView(
            shrinkWrap: true,
            children: [
              _buildHistoryItem('2024-01-15', 'Regular Checkup', 'Dr. Smith'),
              _buildHistoryItem('2023-12-10', 'Blood Test', 'Dr. Johnson'),
              _buildHistoryItem('2023-11-05', 'X-Ray', 'Dr. Brown'),
              _buildHistoryItem('2023-10-20', 'Consultation', 'Dr. Smith'),
            ],
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Close')),
        ],
      ),
    );
  }

  Widget _buildHistoryItem(String date, String procedure, String doctor) {
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: ListTile(
        leading: const Icon(Icons.medical_services),
        title: Text(procedure),
        subtitle: Text('$doctor • $date'),
        trailing: const Icon(Icons.arrow_forward_ios, size: 16),
      ),
    );
  }

  void _editPatient(BuildContext context, Map<String, dynamic> patient) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Edit ${patient['name']}'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                decoration: const InputDecoration(labelText: 'Full Name'),
                controller: TextEditingController(text: patient['name']),
              ),
              const SizedBox(height: 16),
              TextField(
                decoration: const InputDecoration(labelText: 'Age'),
                controller: TextEditingController(text: patient['age'].toString()),
              ),
              const SizedBox(height: 16),
              TextField(
                decoration: const InputDecoration(labelText: 'Medical Condition'),
                controller: TextEditingController(text: patient['condition']),
              ),
              const SizedBox(height: 16),
              DropdownButtonFormField<String>(
                decoration: const InputDecoration(labelText: 'Status'),
                value: patient['status'],
                items: ['Active', 'Stable', 'Critical', 'Discharged']
                    .map((status) => DropdownMenuItem(value: status, child: Text(status)))
                    .toList(),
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
                const SnackBar(content: Text('Patient updated successfully')),
              );
            },
            child: const Text('Save'),
          ),
        ],
      ),
    );
  }
}

class VisitsPage extends StatefulWidget {
  const VisitsPage({super.key});

  @override
  State<VisitsPage> createState() => _VisitsPageState();
}

class _VisitsPageState extends State<VisitsPage> with TickerProviderStateMixin {
  late TabController _tabController;
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';

  final List<Map<String, dynamic>> _visits = [
    {
      'id': 'V001',
      'patient': 'John Doe',
      'doctor': 'Dr. Smith',
      'date': '2024-01-15',
      'time': '09:00 AM',
      'type': 'Consultation',
      'status': 'Completed',
      'room': 'Room 101'
    },
    {
      'id': 'V002',
      'patient': 'Jane Smith',
      'doctor': 'Dr. Johnson',
      'date': '2024-01-15',
      'time': '10:30 AM',
      'type': 'Follow-up',
      'status': 'In Progress',
      'room': 'Room 102'
    },
    {
      'id': 'V003',
      'patient': 'Bob Johnson',
      'doctor': 'Dr. Brown',
      'date': '2024-01-15',
      'time': '02:00 PM',
      'type': 'Emergency',
      'status': 'Scheduled',
      'room': 'ER-1'
    },
    {
      'id': 'V004',
      'patient': 'Alice Brown',
      'doctor': 'Dr. Wilson',
      'date': '2024-01-16',
      'time': '11:00 AM',
      'type': 'Checkup',
      'status': 'Scheduled',
      'room': 'Room 103'
    },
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

  List<Map<String, dynamic>> get _filteredVisits {
    if (_searchQuery.isEmpty) return _visits;
    return _visits.where((visit) =>
      visit['patient'].toLowerCase().contains(_searchQuery.toLowerCase()) ||
      visit['doctor'].toLowerCase().contains(_searchQuery.toLowerCase()) ||
      visit['id'].toLowerCase().contains(_searchQuery.toLowerCase()) ||
      visit['type'].toLowerCase().contains(_searchQuery.toLowerCase())
    ).toList();
  }

  List<Map<String, dynamic>> _getVisitsByStatus(String status) {
    return _filteredVisits.where((visit) => visit['status'] == status).toList();
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('Visits', style: Theme.of(context).textTheme.headlineMedium),
              ElevatedButton.icon(
                onPressed: () => _showScheduleVisitDialog(context),
                icon: const Icon(Icons.add),
                label: const Text('Schedule Visit'),
              ),
            ],
          ),
          const SizedBox(height: 16),
          TextField(
            controller: _searchController,
            decoration: const InputDecoration(
              labelText: 'Search visits...',
              prefixIcon: Icon(Icons.search),
              border: OutlineInputBorder(),
            ),
            onChanged: (value) => setState(() => _searchQuery = value),
          ),
          const SizedBox(height: 16),
          TabBar(
            controller: _tabController,
            tabs: const [
              Tab(text: 'All'),
              Tab(text: 'Scheduled'),
              Tab(text: 'In Progress'),
              Tab(text: 'Completed'),
            ],
          ),
          const SizedBox(height: 16),
          Expanded(
            child: TabBarView(
              controller: _tabController,
              children: [
                _buildVisitsList(_filteredVisits),
                _buildVisitsList(_getVisitsByStatus('Scheduled')),
                _buildVisitsList(_getVisitsByStatus('In Progress')),
                _buildVisitsList(_getVisitsByStatus('Completed')),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildVisitsList(List<Map<String, dynamic>> visits) {
    if (visits.isEmpty) {
      return const Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.medical_services, size: 64, color: Colors.grey),
            SizedBox(height: 16),
            Text('No visits found', style: TextStyle(fontSize: 18, color: Colors.grey)),
          ],
        ),
      );
    }

    return ListView.builder(
      itemCount: visits.length,
      itemBuilder: (context, index) {
        final visit = visits[index];
        final statusColor = _getStatusColor(visit['status']);
        final typeIcon = _getTypeIcon(visit['type']);

        return Card(
          margin: const EdgeInsets.only(bottom: 8),
          child: ListTile(
            leading: CircleAvatar(
              backgroundColor: statusColor.withOpacity(0.2),
              child: Icon(typeIcon, color: statusColor),
            ),
            title: Text('${visit['patient']} - ${visit['type']}'),
            subtitle: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('${visit['doctor']} • ${visit['room']}'),
                Text('${visit['date']} at ${visit['time']}'),
              ],
            ),
            trailing: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Chip(
                  label: Text(visit['status']),
                  backgroundColor: statusColor.withOpacity(0.2),
                  labelStyle: TextStyle(color: statusColor, fontSize: 12),
                ),
                const Icon(Icons.arrow_forward_ios, size: 16),
              ],
            ),
            onTap: () => _showVisitDetails(context, visit),
          ),
        );
      },
    );
  }

  Color _getStatusColor(String status) {
    switch (status.toLowerCase()) {
      case 'completed': return Colors.green;
      case 'in progress': return Colors.orange;
      case 'scheduled': return Colors.blue;
      case 'cancelled': return Colors.red;
      default: return Colors.grey;
    }
  }

  IconData _getTypeIcon(String type) {
    switch (type.toLowerCase()) {
      case 'emergency': return Icons.emergency;
      case 'consultation': return Icons.chat;
      case 'follow-up': return Icons.follow_the_signs;
      case 'checkup': return Icons.health_and_safety;
      case 'surgery': return Icons.local_hospital;
      default: return Icons.medical_services;
    }
  }

  void _showScheduleVisitDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Schedule New Visit'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              DropdownButtonFormField<String>(
                decoration: const InputDecoration(labelText: 'Patient'),
                items: ['John Doe', 'Jane Smith', 'Bob Johnson', 'Alice Brown']
                    .map((patient) => DropdownMenuItem(value: patient, child: Text(patient)))
                    .toList(),
                onChanged: (value) {},
              ),
              const SizedBox(height: 16),
              DropdownButtonFormField<String>(
                decoration: const InputDecoration(labelText: 'Doctor'),
                items: ['Dr. Smith', 'Dr. Johnson', 'Dr. Brown', 'Dr. Wilson']
                    .map((doctor) => DropdownMenuItem(value: doctor, child: Text(doctor)))
                    .toList(),
                onChanged: (value) {},
              ),
              const SizedBox(height: 16),
              TextField(
                decoration: const InputDecoration(
                  labelText: 'Date',
                  suffixIcon: Icon(Icons.calendar_today),
                ),
                readOnly: true,
                onTap: () async {
                  await showDatePicker(
                    context: context,
                    initialDate: DateTime.now(),
                    firstDate: DateTime.now(),
                    lastDate: DateTime.now().add(const Duration(days: 365)),
                  );
                },
              ),
              const SizedBox(height: 16),
              TextField(
                decoration: const InputDecoration(
                  labelText: 'Time',
                  suffixIcon: Icon(Icons.access_time),
                ),
                readOnly: true,
                onTap: () async {
                  await showTimePicker(
                    context: context,
                    initialTime: TimeOfDay.now(),
                  );
                },
              ),
              const SizedBox(height: 16),
              DropdownButtonFormField<String>(
                decoration: const InputDecoration(labelText: 'Visit Type'),
                items: ['Consultation', 'Follow-up', 'Checkup', 'Emergency', 'Surgery']
                    .map((type) => DropdownMenuItem(value: type, child: Text(type)))
                    .toList(),
                onChanged: (value) {},
              ),
              const SizedBox(height: 16),
              DropdownButtonFormField<String>(
                decoration: const InputDecoration(labelText: 'Room'),
                items: ['Room 101', 'Room 102', 'Room 103', 'ER-1', 'Surgery-1']
                    .map((room) => DropdownMenuItem(value: room, child: Text(room)))
                    .toList(),
                onChanged: (value) {},
              ),
              const SizedBox(height: 16),
              const TextField(
                decoration: InputDecoration(labelText: 'Notes (Optional)'),
                maxLines: 3,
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
                const SnackBar(content: Text('Visit scheduled successfully')),
              );
            },
            child: const Text('Schedule'),
          ),
        ],
      ),
    );
  }

  void _showVisitDetails(BuildContext context, Map<String, dynamic> visit) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Visit ${visit['id']}'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildDetailRow('Patient', visit['patient']),
              _buildDetailRow('Doctor', visit['doctor']),
              _buildDetailRow('Date & Time', '${visit['date']} at ${visit['time']}'),
              _buildDetailRow('Type', visit['type']),
              _buildDetailRow('Status', visit['status']),
              _buildDetailRow('Room', visit['room']),
              _buildDetailRow('Duration', '30 minutes'),
              _buildDetailRow('Notes', 'Regular checkup, patient feeling well'),
              const SizedBox(height: 16),
              if (visit['status'] == 'Scheduled') ...[
                Row(
                  children: [
                    Expanded(
                      child: ElevatedButton.icon(
                        onPressed: () {
                          Navigator.pop(context);
                          _startVisit(context, visit);
                        },
                        icon: const Icon(Icons.play_arrow),
                        label: const Text('Start Visit'),
                        style: ElevatedButton.styleFrom(backgroundColor: Colors.green),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: ElevatedButton.icon(
                        onPressed: () {
                          Navigator.pop(context);
                          _cancelVisit(context, visit);
                        },
                        icon: const Icon(Icons.cancel),
                        label: const Text('Cancel'),
                        style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
                      ),
                    ),
                  ],
                ),
              ] else if (visit['status'] == 'In Progress') ...[
                Row(
                  children: [
                    Expanded(
                      child: ElevatedButton.icon(
                        onPressed: () {
                          Navigator.pop(context);
                          _completeVisit(context, visit);
                        },
                        icon: const Icon(Icons.check),
                        label: const Text('Complete'),
                        style: ElevatedButton.styleFrom(backgroundColor: Colors.green),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: ElevatedButton.icon(
                        onPressed: () {
                          Navigator.pop(context);
                          _addNotes(context, visit);
                        },
                        icon: const Icon(Icons.note_add),
                        label: const Text('Add Notes'),
                      ),
                    ),
                  ],
                ),
              ],
            ],
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Close')),
          if (visit['status'] != 'Completed')
            ElevatedButton(
              onPressed: () {
                Navigator.pop(context);
                _editVisit(context, visit);
              },
              child: const Text('Edit'),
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

  void _startVisit(BuildContext context, Map<String, dynamic> visit) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Visit ${visit['id']} started')),
    );
    setState(() {
      visit['status'] = 'In Progress';
    });
  }

  void _completeVisit(BuildContext context, Map<String, dynamic> visit) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Visit ${visit['id']} completed')),
    );
    setState(() {
      visit['status'] = 'Completed';
    });
  }

  void _cancelVisit(BuildContext context, Map<String, dynamic> visit) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Cancel Visit'),
        content: const Text('Are you sure you want to cancel this visit?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('No')),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              setState(() {
                visit['status'] = 'Cancelled';
              });
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text('Visit ${visit['id']} cancelled')),
              );
            },
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            child: const Text('Yes, Cancel'),
          ),
        ],
      ),
    );
  }

  void _addNotes(BuildContext context, Map<String, dynamic> visit) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Add Notes - Visit ${visit['id']}'),
        content: const TextField(
          decoration: InputDecoration(
            labelText: 'Visit Notes',
            border: OutlineInputBorder(),
          ),
          maxLines: 5,
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Notes added successfully')),
              );
            },
            child: const Text('Save Notes'),
          ),
        ],
      ),
    );
  }

  void _editVisit(BuildContext context, Map<String, dynamic> visit) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Edit Visit ${visit['id']}'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                decoration: const InputDecoration(labelText: 'Date'),
                controller: TextEditingController(text: visit['date']),
              ),
              const SizedBox(height: 16),
              TextField(
                decoration: const InputDecoration(labelText: 'Time'),
                controller: TextEditingController(text: visit['time']),
              ),
              const SizedBox(height: 16),
              DropdownButtonFormField<String>(
                decoration: const InputDecoration(labelText: 'Room'),
                value: visit['room'],
                items: ['Room 101', 'Room 102', 'Room 103', 'ER-1', 'Surgery-1']
                    .map((room) => DropdownMenuItem(value: room, child: Text(room)))
                    .toList(),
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
                const SnackBar(content: Text('Visit updated successfully')),
              );
            },
            child: const Text('Save'),
          ),
        ],
      ),
    );
  }
}

class StaffPage extends StatefulWidget {
  const StaffPage({super.key});

  @override
  State<StaffPage> createState() => _StaffPageState();
}

class _StaffPageState extends State<StaffPage> {
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';
  String _selectedDepartment = 'All';

  final List<Map<String, dynamic>> _staff = [
    {
      'name': 'Dr. Sarah Smith',
      'role': 'Doctor',
      'department': 'Cardiology',
      'status': 'Available',
      'phone': '+1 (555) 123-4567',
      'email': 'sarah.smith@geraye.com',
      'experience': '15 years',
      'specialization': 'Cardiac Surgery'
    },
    {
      'name': 'Nurse Johnson',
      'role': 'Nurse',
      'department': 'Emergency',
      'status': 'On Duty',
      'phone': '+1 (555) 234-5678',
      'email': 'johnson@geraye.com',
      'experience': '8 years',
      'specialization': 'Emergency Care'
    },
    {
      'name': 'Dr. Michael Brown',
      'role': 'Doctor',
      'department': 'Pediatrics',
      'status': 'In Surgery',
      'phone': '+1 (555) 345-6789',
      'email': 'michael.brown@geraye.com',
      'experience': '12 years',
      'specialization': 'Pediatric Medicine'
    },
    {
      'name': 'Admin Wilson',
      'role': 'Admin',
      'department': 'Administration',
      'status': 'Available',
      'phone': '+1 (555) 456-7890',
      'email': 'wilson@geraye.com',
      'experience': '5 years',
      'specialization': 'Healthcare Administration'
    },
    {
      'name': 'Tech Davis',
      'role': 'Technician',
      'department': 'Radiology',
      'status': 'Available',
      'phone': '+1 (555) 567-8901',
      'email': 'davis@geraye.com',
      'experience': '6 years',
      'specialization': 'Medical Imaging'
    },
  ];

  List<Map<String, dynamic>> get _filteredStaff {
    var filtered = _staff;

    if (_selectedDepartment != 'All') {
      filtered = filtered.where((staff) => staff['department'] == _selectedDepartment).toList();
    }

    if (_searchQuery.isNotEmpty) {
      filtered = filtered.where((staff) =>
        staff['name'].toLowerCase().contains(_searchQuery.toLowerCase()) ||
        staff['role'].toLowerCase().contains(_searchQuery.toLowerCase()) ||
        staff['department'].toLowerCase().contains(_searchQuery.toLowerCase()) ||
        staff['specialization'].toLowerCase().contains(_searchQuery.toLowerCase())
      ).toList();
    }

    return filtered;
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('Staff', style: Theme.of(context).textTheme.headlineMedium),
              ElevatedButton.icon(
                onPressed: () => _showAddStaffDialog(context),
                icon: const Icon(Icons.add),
                label: const Text('Add Staff'),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                flex: 2,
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
              Expanded(
                child: DropdownButtonFormField<String>(
                  decoration: const InputDecoration(
                    labelText: 'Department',
                    border: OutlineInputBorder(),
                  ),
                  value: _selectedDepartment,
                  items: ['All', 'Cardiology', 'Emergency', 'Pediatrics', 'Administration', 'Radiology']
                      .map((dept) => DropdownMenuItem(value: dept, child: Text(dept)))
                      .toList(),
                  onChanged: (value) => setState(() => _selectedDepartment = value!),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Expanded(
            child: ListView.builder(
              itemCount: _filteredStaff.length,
              itemBuilder: (context, index) {
                final staff = _filteredStaff[index];
                final statusColor = _getStatusColor(staff['status']);
                final roleIcon = _getRoleIcon(staff['role']);

                return Card(
                  margin: const EdgeInsets.only(bottom: 8),
                  child: ListTile(
                    leading: CircleAvatar(
                      backgroundColor: statusColor.withOpacity(0.2),
                      child: Icon(roleIcon, color: statusColor),
                    ),
                    title: Text(staff['name']),
                    subtitle: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('${staff['role']} • ${staff['department']}'),
                        Text('${staff['specialization']} • ${staff['experience']}'),
                      ],
                    ),
                    trailing: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Chip(
                          label: Text(staff['status']),
                          backgroundColor: statusColor.withOpacity(0.2),
                          labelStyle: TextStyle(color: statusColor, fontSize: 12),
                        ),
                        const Icon(Icons.arrow_forward_ios, size: 16),
                      ],
                    ),
                    onTap: () => _showStaffDetails(context, staff),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Color _getStatusColor(String status) {
    switch (status.toLowerCase()) {
      case 'available': return Colors.green;
      case 'on duty': return Colors.blue;
      case 'in surgery': return Colors.orange;
      case 'off duty': return Colors.grey;
      case 'on leave': return Colors.red;
      default: return Colors.grey;
    }
  }

  IconData _getRoleIcon(String role) {
    switch (role.toLowerCase()) {
      case 'doctor': return Icons.medical_services;
      case 'nurse': return Icons.local_hospital;
      case 'admin': return Icons.admin_panel_settings;
      case 'technician': return Icons.engineering;
      default: return Icons.person;
    }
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
                items: ['Doctor', 'Nurse', 'Admin', 'Technician']
                    .map((role) => DropdownMenuItem(value: role, child: Text(role)))
                    .toList(),
                onChanged: (value) {},
              ),
              const SizedBox(height: 16),
              DropdownButtonFormField<String>(
                decoration: const InputDecoration(labelText: 'Department'),
                items: ['Cardiology', 'Emergency', 'Pediatrics', 'Administration', 'Radiology']
                    .map((dept) => DropdownMenuItem(value: dept, child: Text(dept)))
                    .toList(),
                onChanged: (value) {},
              ),
              const SizedBox(height: 16),
              const TextField(decoration: InputDecoration(labelText: 'Phone Number')),
              const SizedBox(height: 16),
              const TextField(decoration: InputDecoration(labelText: 'Email')),
              const SizedBox(height: 16),
              const TextField(decoration: InputDecoration(labelText: 'Specialization')),
              const SizedBox(height: 16),
              const TextField(decoration: InputDecoration(labelText: 'Years of Experience')),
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
              _buildDetailRow('Specialization', staff['specialization']),
              _buildDetailRow('Experience', staff['experience']),
              _buildDetailRow('Phone', staff['phone']),
              _buildDetailRow('Email', staff['email']),
              _buildDetailRow('Shift', 'Day Shift (8 AM - 6 PM)'),
              _buildDetailRow('License', 'MD-12345'),
              const SizedBox(height: 16),
              Row(
                children: [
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
                  const SizedBox(width: 8),
                  Expanded(
                    child: ElevatedButton.icon(
                      onPressed: () {
                        Navigator.pop(context);
                        _contactStaff(context, staff);
                      },
                      icon: const Icon(Icons.phone),
                      label: const Text('Contact'),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Close')),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              _editStaff(context, staff);
            },
            child: const Text('Edit'),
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
              _buildScheduleItem('Monday', '8:00 AM - 6:00 PM', 'Day Shift'),
              _buildScheduleItem('Tuesday', '8:00 AM - 6:00 PM', 'Day Shift'),
              _buildScheduleItem('Wednesday', 'Off', 'Rest Day'),
              _buildScheduleItem('Thursday', '8:00 AM - 6:00 PM', 'Day Shift'),
              _buildScheduleItem('Friday', '8:00 AM - 6:00 PM', 'Day Shift'),
              _buildScheduleItem('Saturday', '10:00 AM - 4:00 PM', 'Half Day'),
              _buildScheduleItem('Sunday', 'Off', 'Rest Day'),
            ],
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Close')),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Schedule updated')),
              );
            },
            child: const Text('Edit Schedule'),
          ),
        ],
      ),
    );
  }

  Widget _buildScheduleItem(String day, String time, String type) {
    return Card(
      margin: const EdgeInsets.only(bottom: 4),
      child: ListTile(
        leading: Icon(
          time == 'Off' ? Icons.free_breakfast : Icons.schedule,
          color: time == 'Off' ? Colors.grey : Colors.green,
        ),
        title: Text(day),
        subtitle: Text(type),
        trailing: Text(time, style: const TextStyle(fontWeight: FontWeight.bold)),
      ),
    );
  }

  void _contactStaff(BuildContext context, Map<String, dynamic> staff) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Contact ${staff['name']}'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.phone),
              title: Text('Call ${staff['phone']}'),
              onTap: () {
                Navigator.pop(context);
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text('Calling ${staff['name']}...')),
                );
              },
            ),
            ListTile(
              leading: const Icon(Icons.email),
              title: Text('Email ${staff['email']}'),
              onTap: () {
                Navigator.pop(context);
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text('Opening email to ${staff['name']}...')),
                );
              },
            ),
            ListTile(
              leading: const Icon(Icons.message),
              title: const Text('Send Message'),
              onTap: () {
                Navigator.pop(context);
                _sendMessage(context, staff);
              },
            ),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Close')),
        ],
      ),
    );
  }

  void _sendMessage(BuildContext context, Map<String, dynamic> staff) {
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
              DropdownButtonFormField<String>(
                decoration: const InputDecoration(labelText: 'Status'),
                value: staff['status'],
                items: ['Available', 'On Duty', 'In Surgery', 'Off Duty', 'On Leave']
                    .map((status) => DropdownMenuItem(value: status, child: Text(status)))
                    .toList(),
                onChanged: (value) {},
              ),
              const SizedBox(height: 16),
              TextField(
                decoration: const InputDecoration(labelText: 'Phone'),
                controller: TextEditingController(text: staff['phone']),
              ),
              const SizedBox(height: 16),
              TextField(
                decoration: const InputDecoration(labelText: 'Email'),
                controller: TextEditingController(text: staff['email']),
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
                const SnackBar(content: Text('Staff member updated successfully')),
              );
            },
            child: const Text('Save'),
          ),
        ],
      ),
    );
  }
}

class AnalyticsPage extends StatelessWidget {
  const AnalyticsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Analytics',
            style: Theme.of(context).textTheme.headlineMedium,
          ),
          const SizedBox(height: 20),
          Expanded(
            child: GridView.count(
              crossAxisCount: 2,
              crossAxisSpacing: 16,
              mainAxisSpacing: 16,
              children: [
                _buildAnalyticsCard(context, 'Patient Growth', '+12%', Icons.trending_up, Colors.green),
                _buildAnalyticsCard(context, 'Revenue', '\$45,678', Icons.attach_money, Colors.blue),
                _buildAnalyticsCard(context, 'Satisfaction', '4.8/5', Icons.star, Colors.orange),
                _buildAnalyticsCard(context, 'Efficiency', '94%', Icons.speed, Colors.purple),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAnalyticsCard(BuildContext context, String title, String value, IconData icon, Color color) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 48, color: color),
            const SizedBox(height: 8),
            Text(value, style: Theme.of(context).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.bold, color: color)),
            Text(title, style: Theme.of(context).textTheme.bodyMedium, textAlign: TextAlign.center),
          ],
        ),
      ),
    );
  }
}

class InventoryPage extends StatelessWidget {
  const InventoryPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('Inventory', style: Theme.of(context).textTheme.headlineMedium),
              ElevatedButton.icon(
                onPressed: () => _showAddItemDialog(context),
                icon: const Icon(Icons.add),
                label: const Text('Add Item'),
              ),
            ],
          ),
          const SizedBox(height: 20),
          Expanded(
            child: ListView.builder(
              itemCount: 15,
              itemBuilder: (context, index) {
                final items = ['Syringes', 'Bandages', 'Masks', 'Gloves', 'Thermometers'];
                final quantities = [150, 89, 234, 67, 45];
                final statuses = ['In Stock', 'Low Stock', 'In Stock', 'Critical', 'In Stock'];
                final colors = [Colors.green, Colors.orange, Colors.green, Colors.red, Colors.green];

                return Card(
                  margin: const EdgeInsets.only(bottom: 8),
                  child: ListTile(
                    leading: const Icon(Icons.inventory),
                    title: Text(items[index % items.length]),
                    subtitle: Text('Quantity: ${quantities[index % quantities.length]}'),
                    trailing: Chip(
                      label: Text(statuses[index % statuses.length]),
                      backgroundColor: colors[index % colors.length].withOpacity(0.2),
                      labelStyle: TextStyle(color: colors[index % colors.length]),
                    ),
                    onTap: () => _showItemDetails(context, items[index % items.length]),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  void _showAddItemDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Add Inventory Item'),
        content: const Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(decoration: InputDecoration(labelText: 'Item Name')),
            SizedBox(height: 16),
            TextField(decoration: InputDecoration(labelText: 'Quantity')),
            SizedBox(height: 16),
            TextField(decoration: InputDecoration(labelText: 'Minimum Stock Level')),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
          ElevatedButton(onPressed: () => Navigator.pop(context), child: const Text('Add')),
        ],
      ),
    );
  }

  void _showItemDetails(BuildContext context, String itemName) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(itemName),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Current Stock: 150'),
            Text('Minimum Level: 50'),
            Text('Last Restocked: 2 days ago'),
            Text('Supplier: Medical Supplies Inc.'),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Close')),
          ElevatedButton(onPressed: () => Navigator.pop(context), child: const Text('Restock')),
        ],
      ),
    );
  }
}

class InsurancePage extends StatelessWidget {
  const InsurancePage({super.key});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Insurance', style: Theme.of(context).textTheme.headlineMedium),
          const SizedBox(height: 20),
          Expanded(
            child: ListView.builder(
              itemCount: 8,
              itemBuilder: (context, index) {
                final companies = ['Blue Cross', 'Aetna', 'Cigna', 'UnitedHealth'];
                final statuses = ['Active', 'Pending', 'Active', 'Expired'];
                final colors = [Colors.green, Colors.orange, Colors.green, Colors.red];

                return Card(
                  margin: const EdgeInsets.only(bottom: 8),
                  child: ListTile(
                    leading: const Icon(Icons.health_and_safety),
                    title: Text('Policy ${index + 1}'),
                    subtitle: Text('Provider: ${companies[index % companies.length]}'),
                    trailing: Chip(
                      label: Text(statuses[index % statuses.length]),
                      backgroundColor: colors[index % colors.length].withOpacity(0.2),
                      labelStyle: TextStyle(color: colors[index % colors.length]),
                    ),
                    onTap: () => _showPolicyDetails(context, index + 1),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  void _showPolicyDetails(BuildContext context, int policyNumber) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Policy $policyNumber'),
        content: const Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Policy Number: POL-2024-001'),
            Text('Coverage: Comprehensive'),
            Text('Deductible: \$500'),
            Text('Premium: \$250/month'),
            Text('Expires: Dec 31, 2024'),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Close')),
          ElevatedButton(onPressed: () => Navigator.pop(context), child: const Text('File Claim')),
        ],
      ),
    );
  }
}

class MarketingPage extends StatelessWidget {
  const MarketingPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('Marketing', style: Theme.of(context).textTheme.headlineMedium),
              ElevatedButton.icon(
                onPressed: () => _showCreateCampaignDialog(context),
                icon: const Icon(Icons.add),
                label: const Text('New Campaign'),
              ),
            ],
          ),
          const SizedBox(height: 20),
          Expanded(
            child: ListView.builder(
              itemCount: 6,
              itemBuilder: (context, index) {
                final campaigns = ['Health Checkup Drive', 'Vaccination Campaign', 'Wellness Program'];
                final statuses = ['Active', 'Scheduled', 'Completed'];
                final colors = [Colors.green, Colors.blue, Colors.grey];

                return Card(
                  margin: const EdgeInsets.only(bottom: 8),
                  child: ListTile(
                    leading: const Icon(Icons.campaign),
                    title: Text(campaigns[index % campaigns.length]),
                    subtitle: Text('Reach: ${(index + 1) * 1000} people'),
                    trailing: Chip(
                      label: Text(statuses[index % statuses.length]),
                      backgroundColor: colors[index % colors.length].withOpacity(0.2),
                      labelStyle: TextStyle(color: colors[index % colors.length]),
                    ),
                    onTap: () => _showCampaignDetails(context, campaigns[index % campaigns.length]),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  void _showCreateCampaignDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Create Campaign'),
        content: const Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(decoration: InputDecoration(labelText: 'Campaign Name')),
            SizedBox(height: 16),
            TextField(decoration: InputDecoration(labelText: 'Target Audience')),
            SizedBox(height: 16),
            TextField(decoration: InputDecoration(labelText: 'Budget')),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
          ElevatedButton(onPressed: () => Navigator.pop(context), child: const Text('Create')),
        ],
      ),
    );
  }

  void _showCampaignDetails(BuildContext context, String campaignName) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(campaignName),
        content: const Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Status: Active'),
            Text('Budget: \$5,000'),
            Text('Reach: 2,500 people'),
            Text('Engagement: 15%'),
            Text('Conversions: 45'),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Close')),
          ElevatedButton(onPressed: () => Navigator.pop(context), child: const Text('Edit')),
        ],
      ),
    );
  }
}

class EmergencyPage extends StatelessWidget {
  const EmergencyPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Emergency', style: Theme.of(context).textTheme.headlineMedium?.copyWith(color: Colors.red)),
          const SizedBox(height: 20),
          // Emergency Actions
          Card(
            color: Colors.red.shade50,
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                children: [
                  Text('Quick Actions', style: Theme.of(context).textTheme.titleLarge?.copyWith(color: Colors.red)),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      Expanded(
                        child: ElevatedButton.icon(
                          onPressed: () => _triggerEmergencyAlert(context),
                          icon: const Icon(Icons.warning),
                          label: const Text('Emergency Alert'),
                          style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: ElevatedButton.icon(
                          onPressed: () => _callEmergencyServices(context),
                          icon: const Icon(Icons.phone),
                          label: const Text('Call 911'),
                          style: ElevatedButton.styleFrom(backgroundColor: Colors.orange),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 20),
          Text('Recent Emergencies', style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: 10),
          Expanded(
            child: ListView.builder(
              itemCount: 5,
              itemBuilder: (context, index) {
                final emergencies = ['Cardiac Arrest', 'Severe Allergic Reaction', 'Trauma', 'Respiratory Distress'];
                final times = ['2 min ago', '15 min ago', '1 hour ago', '3 hours ago'];

                return Card(
                  margin: const EdgeInsets.only(bottom: 8),
                  child: ListTile(
                    leading: Icon(Icons.emergency, color: Colors.red),
                    title: Text(emergencies[index % emergencies.length]),
                    subtitle: Text('Time: ${times[index % times.length]}'),
                    trailing: Chip(
                      label: Text(index == 0 ? 'Active' : 'Resolved'),
                      backgroundColor: index == 0 ? Colors.red.withOpacity(0.2) : Colors.green.withOpacity(0.2),
                      labelStyle: TextStyle(color: index == 0 ? Colors.red : Colors.green),
                    ),
                    onTap: () => _showEmergencyDetails(context, emergencies[index % emergencies.length]),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  void _triggerEmergencyAlert(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Emergency Alert Triggered'),
        content: const Text('All staff have been notified. Emergency response team is being dispatched.'),
        actions: [
          ElevatedButton(
            onPressed: () => Navigator.pop(context),
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            child: const Text('OK'),
          ),
        ],
      ),
    );
  }

  void _callEmergencyServices(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Calling Emergency Services'),
        content: const Text('Connecting to 911...'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
        ],
      ),
    );
  }

  void _showEmergencyDetails(BuildContext context, String emergencyType) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(emergencyType),
        content: const Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Patient: John Doe'),
            Text('Location: Room 205'),
            Text('Severity: Critical'),
            Text('Response Team: Dr. Smith, Nurse Johnson'),
            Text('Status: Under treatment'),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Close')),
        ],
      ),
    );
  }
}

class SettingsPage extends StatelessWidget {
  const SettingsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Settings', style: Theme.of(context).textTheme.headlineMedium),
          const SizedBox(height: 20),
          Expanded(
            child: ListView(
              children: [
                Card(
                  child: Column(
                    children: [
                      ListTile(
                        leading: const Icon(Icons.person),
                        title: const Text('Profile'),
                        subtitle: const Text('Manage your profile information'),
                        trailing: const Icon(Icons.arrow_forward_ios),
                        onTap: () => _showProfileDialog(context),
                      ),
                      const Divider(),
                      ListTile(
                        leading: const Icon(Icons.notifications),
                        title: const Text('Notifications'),
                        subtitle: const Text('Configure notification preferences'),
                        trailing: const Icon(Icons.arrow_forward_ios),
                        onTap: () => _showNotificationSettings(context),
                      ),
                      const Divider(),
                      ListTile(
                        leading: const Icon(Icons.security),
                        title: const Text('Security'),
                        subtitle: const Text('Password and security settings'),
                        trailing: const Icon(Icons.arrow_forward_ios),
                        onTap: () => _showSecuritySettings(context),
                      ),
                      const Divider(),
                      ListTile(
                        leading: const Icon(Icons.palette),
                        title: const Text('Theme'),
                        subtitle: const Text('Light/Dark mode preferences'),
                        trailing: const Icon(Icons.arrow_forward_ios),
                        onTap: () => _showThemeSettings(context),
                      ),
                      const Divider(),
                      ListTile(
                        leading: const Icon(Icons.language),
                        title: const Text('Language'),
                        subtitle: const Text('Choose your preferred language'),
                        trailing: const Icon(Icons.arrow_forward_ios),
                        onTap: () => _showLanguageSettings(context),
                      ),
                      const Divider(),
                      ListTile(
                        leading: const Icon(Icons.backup),
                        title: const Text('Backup & Sync'),
                        subtitle: const Text('Data backup and synchronization'),
                        trailing: const Icon(Icons.arrow_forward_ios),
                        onTap: () => _showBackupSettings(context),
                      ),
                      const Divider(),
                      ListTile(
                        leading: const Icon(Icons.help),
                        title: const Text('Help & Support'),
                        subtitle: const Text('Get help and contact support'),
                        trailing: const Icon(Icons.arrow_forward_ios),
                        onTap: () => _showHelpDialog(context),
                      ),
                      const Divider(),
                      ListTile(
                        leading: const Icon(Icons.info),
                        title: const Text('About'),
                        subtitle: const Text('Geraye Healthcare v1.0.0'),
                        onTap: () => _showAboutDialog(context),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 20),
                Card(
                  color: Colors.red.shade50,
                  child: ListTile(
                    leading: Icon(Icons.logout, color: Colors.red),
                    title: Text('Logout', style: TextStyle(color: Colors.red)),
                    subtitle: const Text('Sign out of your account'),
                    onTap: () => _showLogoutDialog(context),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  void _showProfileDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Profile Settings'),
        content: const Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            CircleAvatar(radius: 40, child: Icon(Icons.person, size: 40)),
            SizedBox(height: 16),
            TextField(decoration: InputDecoration(labelText: 'Full Name')),
            SizedBox(height: 16),
            TextField(decoration: InputDecoration(labelText: 'Email')),
            SizedBox(height: 16),
            TextField(decoration: InputDecoration(labelText: 'Phone')),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
          ElevatedButton(onPressed: () => Navigator.pop(context), child: const Text('Save')),
        ],
      ),
    );
  }

  void _showNotificationSettings(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Notification Settings'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            SwitchListTile(
              title: const Text('Push Notifications'),
              value: true,
              onChanged: (value) {},
            ),
            SwitchListTile(
              title: const Text('Email Notifications'),
              value: false,
              onChanged: (value) {},
            ),
            SwitchListTile(
              title: const Text('Emergency Alerts'),
              value: true,
              onChanged: (value) {},
            ),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Close')),
        ],
      ),
    );
  }

  void _showSecuritySettings(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Security Settings'),
        content: const Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: Icon(Icons.lock),
              title: Text('Change Password'),
              trailing: Icon(Icons.arrow_forward_ios),
            ),
            ListTile(
              leading: Icon(Icons.fingerprint),
              title: Text('Biometric Login'),
              trailing: Icon(Icons.arrow_forward_ios),
            ),
            ListTile(
              leading: Icon(Icons.security),
              title: Text('Two-Factor Authentication'),
              trailing: Icon(Icons.arrow_forward_ios),
            ),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Close')),
        ],
      ),
    );
  }

  void _showThemeSettings(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Theme Settings'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            RadioListTile(
              title: const Text('Light Mode'),
              value: 'light',
              groupValue: 'system',
              onChanged: (value) {},
            ),
            RadioListTile(
              title: const Text('Dark Mode'),
              value: 'dark',
              groupValue: 'system',
              onChanged: (value) {},
            ),
            RadioListTile(
              title: const Text('System Default'),
              value: 'system',
              groupValue: 'system',
              onChanged: (value) {},
            ),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Close')),
        ],
      ),
    );
  }

  void _showLanguageSettings(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Language Settings'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            RadioListTile(
              title: const Text('English'),
              value: 'en',
              groupValue: 'en',
              onChanged: (value) {},
            ),
            RadioListTile(
              title: const Text('Amharic'),
              value: 'am',
              groupValue: 'en',
              onChanged: (value) {},
            ),
            RadioListTile(
              title: const Text('Oromo'),
              value: 'or',
              groupValue: 'en',
              onChanged: (value) {},
            ),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Close')),
        ],
      ),
    );
  }

  void _showBackupSettings(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Backup & Sync'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            SwitchListTile(
              title: const Text('Auto Backup'),
              subtitle: const Text('Automatically backup data'),
              value: true,
              onChanged: (value) {},
            ),
            SwitchListTile(
              title: const Text('Cloud Sync'),
              subtitle: const Text('Sync data across devices'),
              value: false,
              onChanged: (value) {},
            ),
            ListTile(
              leading: const Icon(Icons.backup),
              title: const Text('Backup Now'),
              subtitle: const Text('Last backup: 2 hours ago'),
              trailing: const Icon(Icons.arrow_forward_ios),
            ),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Close')),
        ],
      ),
    );
  }

  void _showHelpDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Help & Support'),
        content: const Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: Icon(Icons.book),
              title: Text('User Guide'),
              subtitle: Text('Learn how to use the app'),
            ),
            ListTile(
              leading: Icon(Icons.video_library),
              title: Text('Video Tutorials'),
              subtitle: Text('Watch step-by-step guides'),
            ),
            ListTile(
              leading: Icon(Icons.chat),
              title: Text('Live Chat'),
              subtitle: Text('Chat with our support team'),
            ),
            ListTile(
              leading: Icon(Icons.email),
              title: Text('Email Support'),
              subtitle: Text('support@gerayehealthcare.com'),
            ),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Close')),
        ],
      ),
    );
  }

  void _showAboutDialog(BuildContext context) {
    showAboutDialog(
      context: context,
      applicationName: 'Geraye Healthcare',
      applicationVersion: '1.0.0',
      applicationIcon: const Icon(Icons.local_hospital, size: 48),
      children: const [
        Text('A comprehensive healthcare management system designed to streamline medical operations and improve patient care.'),
        SizedBox(height: 16),
        Text('© 2024 Geraye Healthcare. All rights reserved.'),
      ],
    );
  }

  void _showLogoutDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Logout'),
        content: const Text('Are you sure you want to logout?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Logged out successfully')),
              );
            },
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            child: const Text('Logout'),
          ),
        ],
      ),
    );
  }
}
