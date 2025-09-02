import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/router/app_router.dart';
import '../../../data/models/patient_model.dart';
import '../../widgets/healthcare/visit_card.dart';
import '../../widgets/common/loading_widget.dart';

class PatientDetailPage extends ConsumerStatefulWidget {
  final String patientId;

  const PatientDetailPage({
    super.key,
    required this.patientId,
  });

  @override
  ConsumerState<PatientDetailPage> createState() => _PatientDetailPageState();
}

class _PatientDetailPageState extends ConsumerState<PatientDetailPage>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 4, vsync: this);
    _loadPatientData();
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  void _loadPatientData() {
    // Load patient data
    // ref.read(patientDetailProvider.notifier).loadPatient(widget.patientId);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final patient = _getMockPatient(); // Replace with actual provider data
    
    return Scaffold(
      body: NestedScrollView(
        headerSliverBuilder: (context, innerBoxIsScrolled) {
          return [
            SliverAppBar(
              expandedHeight: 200,
              pinned: true,
              backgroundColor: theme.colorScheme.primary,
              foregroundColor: theme.colorScheme.onPrimary,
              flexibleSpace: FlexibleSpaceBar(
                title: Text(patient.fullName),
                background: Container(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [
                        theme.colorScheme.primary,
                        theme.colorScheme.primary.withOpacity(0.8),
                      ],
                    ),
                  ),
                  child: _buildPatientHeader(context, patient),
                ),
              ),
              actions: [
                IconButton(
                  icon: const Icon(Icons.edit),
                  onPressed: () => AppNavigation.toPatientEdit(context, widget.patientId),
                ),
                PopupMenuButton(
                  itemBuilder: (context) => [
                    const PopupMenuItem(
                      value: 'call',
                      child: ListTile(
                        leading: Icon(Icons.phone),
                        title: Text('Call Patient'),
                        contentPadding: EdgeInsets.zero,
                      ),
                    ),
                    const PopupMenuItem(
                      value: 'message',
                      child: ListTile(
                        leading: Icon(Icons.message),
                        title: Text('Send Message'),
                        contentPadding: EdgeInsets.zero,
                      ),
                    ),
                    const PopupMenuItem(
                      value: 'schedule',
                      child: ListTile(
                        leading: Icon(Icons.calendar_today),
                        title: Text('Schedule Visit'),
                        contentPadding: EdgeInsets.zero,
                      ),
                    ),
                    const PopupMenuItem(
                      value: 'delete',
                      child: ListTile(
                        leading: Icon(Icons.delete, color: Colors.red),
                        title: Text('Delete Patient', style: TextStyle(color: Colors.red)),
                        contentPadding: EdgeInsets.zero,
                      ),
                    ),
                  ],
                  onSelected: (value) => _handleMenuAction(value, patient),
                ),
              ],
            ),
            SliverPersistentHeader(
              pinned: true,
              delegate: _SliverTabBarDelegate(
                TabBar(
                  controller: _tabController,
                  tabs: const [
                    Tab(text: 'Overview'),
                    Tab(text: 'Visits'),
                    Tab(text: 'Medical'),
                    Tab(text: 'Insurance'),
                  ],
                ),
              ),
            ),
          ];
        },
        body: TabBarView(
          controller: _tabController,
          children: [
            _buildOverviewTab(context, patient),
            _buildVisitsTab(context, patient),
            _buildMedicalTab(context, patient),
            _buildInsuranceTab(context, patient),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => AppNavigation.toVisitCreate(context, patientId: widget.patientId),
        child: const Icon(Icons.add),
      ),
    );
  }

  Widget _buildPatientHeader(BuildContext context, PatientModel patient) {
    final theme = Theme.of(context);
    
    return Padding(
      padding: const EdgeInsets.all(20),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.end,
        children: [
          Row(
            children: [
              CircleAvatar(
                radius: 30,
                backgroundColor: theme.colorScheme.onPrimary.withOpacity(0.2),
                child: Text(
                  patient.initials,
                  style: TextStyle(
                    color: theme.colorScheme.onPrimary,
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const SizedBox(height: 20), // Space for title
                    Row(
                      children: [
                        Icon(
                          Icons.phone,
                          size: 16,
                          color: theme.colorScheme.onPrimary.withOpacity(0.8),
                        ),
                        const SizedBox(width: 4),
                        Text(
                          patient.phoneNumber ?? 'No phone',
                          style: TextStyle(
                            color: theme.colorScheme.onPrimary.withOpacity(0.8),
                            fontSize: 14,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        Icon(
                          Icons.cake,
                          size: 16,
                          color: theme.colorScheme.onPrimary.withOpacity(0.8),
                        ),
                        const SizedBox(width: 4),
                        Text(
                          patient.ageDisplay,
                          style: TextStyle(
                            color: theme.colorScheme.onPrimary.withOpacity(0.8),
                            fontSize: 14,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: patient.isActive ? Colors.green : Colors.grey,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  patient.status.toUpperCase(),
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildOverviewTab(BuildContext context, PatientModel patient) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildInfoSection('Personal Information', [
            _buildInfoRow('Full Name', patient.fullName),
            _buildInfoRow('Email', patient.email ?? 'Not provided'),
            _buildInfoRow('Phone', patient.phoneNumber ?? 'Not provided'),
            _buildInfoRow('Date of Birth', patient.dateOfBirth ?? 'Not provided'),
            _buildInfoRow('Gender', patient.gender ?? 'Not specified'),
            _buildInfoRow('Blood Type', patient.bloodType ?? 'Unknown'),
          ]),
          
          const SizedBox(height: 24),
          
          _buildInfoSection('Address Information', [
            _buildInfoRow('Address', patient.address ?? 'Not provided'),
            _buildInfoRow('City', patient.city ?? 'Not provided'),
            _buildInfoRow('State', patient.state ?? 'Not provided'),
            _buildInfoRow('Country', patient.country ?? 'Not provided'),
          ]),
          
          const SizedBox(height: 24),
          
          _buildInfoSection('Emergency Contact', [
            _buildInfoRow('Name', patient.emergencyContactName ?? 'Not provided'),
            _buildInfoRow('Phone', patient.emergencyContactPhone ?? 'Not provided'),
            _buildInfoRow('Relationship', patient.emergencyContactRelationship ?? 'Not specified'),
          ]),
          
          const SizedBox(height: 24),
          
          _buildInfoSection('Physical Information', [
            _buildInfoRow('Height', patient.height != null ? '${patient.height} cm' : 'Not recorded'),
            _buildInfoRow('Weight', patient.weight != null ? '${patient.weight} kg' : 'Not recorded'),
            _buildInfoRow('BMI', patient.bmi != null ? '${patient.bmi!.toStringAsFixed(1)} (${patient.bmiCategory})' : 'Not calculated'),
          ]),
        ],
      ),
    );
  }

  Widget _buildVisitsTab(BuildContext context, PatientModel patient) {
    // Mock visits data
    final visits = _getMockVisits();
    
    return ListView.builder(
      padding: const EdgeInsets.all(8),
      itemCount: visits.length,
      itemBuilder: (context, index) {
        final visit = visits[index];
        return VisitCard(
          visit: visit,
          onTap: () => AppNavigation.toVisitDetail(context, visit.id.toString()),
          onCheckIn: () => _checkInVisit(visit),
          onCheckOut: () => _checkOutVisit(visit),
          onComplete: () => _completeVisit(visit),
        );
      },
    );
  }

  Widget _buildMedicalTab(BuildContext context, PatientModel patient) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildInfoSection('Medical History', [
            _buildInfoRow('History', patient.medicalHistory ?? 'No medical history recorded'),
          ]),
          
          const SizedBox(height: 24),
          
          _buildInfoSection('Allergies', [
            _buildInfoRow('Known Allergies', patient.allergies ?? 'No known allergies'),
          ]),
          
          const SizedBox(height: 24),
          
          _buildInfoSection('Current Medications', [
            _buildInfoRow('Medications', patient.currentMedications ?? 'No current medications'),
          ]),
          
          const SizedBox(height: 24),
          
          _buildInfoSection('Notes', [
            _buildInfoRow('Additional Notes', patient.notes ?? 'No additional notes'),
          ]),
        ],
      ),
    );
  }

  Widget _buildInsuranceTab(BuildContext context, PatientModel patient) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildInfoSection('Insurance Information', [
            _buildInfoRow('Provider', patient.insuranceProvider ?? 'No insurance provider'),
            _buildInfoRow('Policy Number', patient.insurancePolicyNumber ?? 'No policy number'),
          ]),
          
          const SizedBox(height: 24),
          
          if (patient.hasInsurance) ...[
            Text(
              'Insurance Claims',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 16),
            // Add insurance claims list here
            const Card(
              child: ListTile(
                leading: Icon(Icons.receipt_long),
                title: Text('No claims found'),
                subtitle: Text('No insurance claims have been submitted yet'),
              ),
            ),
          ] else ...[
            const Card(
              child: ListTile(
                leading: Icon(Icons.info_outline),
                title: Text('No Insurance Information'),
                subtitle: Text('This patient does not have insurance information on file'),
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildInfoSection(String title, List<Widget> children) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: Theme.of(context).textTheme.titleLarge?.copyWith(
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 16),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: children,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildInfoRow(String label, String value) {
    final theme = Theme.of(context);
    
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 120,
            child: Text(
              label,
              style: theme.textTheme.bodyMedium?.copyWith(
                fontWeight: FontWeight.w600,
                color: theme.colorScheme.onSurface.withOpacity(0.7),
              ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: theme.textTheme.bodyMedium,
            ),
          ),
        ],
      ),
    );
  }

  void _handleMenuAction(String action, PatientModel patient) {
    switch (action) {
      case 'call':
        // Implement call functionality
        break;
      case 'message':
        // Navigate to chat
        break;
      case 'schedule':
        AppNavigation.toVisitCreate(context, patientId: widget.patientId);
        break;
      case 'delete':
        _showDeleteConfirmation(patient);
        break;
    }
  }

  void _showDeleteConfirmation(PatientModel patient) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Patient'),
        content: Text('Are you sure you want to delete ${patient.fullName}? This action cannot be undone.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              // Implement delete functionality
              Navigator.pop(context); // Go back to patients list
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
              foregroundColor: Colors.white,
            ),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
  }

  void _checkInVisit(dynamic visit) {
    // Implement check-in functionality
  }

  void _checkOutVisit(dynamic visit) {
    // Implement check-out functionality
  }

  void _completeVisit(dynamic visit) {
    // Implement complete visit functionality
  }

  PatientModel _getMockPatient() {
    return PatientModel(
      id: int.parse(widget.patientId),
      fullName: 'John Doe',
      email: 'john.doe@email.com',
      phoneNumber: '+1234567890',
      dateOfBirth: '1985-06-15',
      gender: 'male',
      address: '123 Main St',
      city: 'New York',
      state: 'NY',
      country: 'USA',
      bloodType: 'O+',
      height: 175.0,
      weight: 70.0,
      medicalHistory: 'No significant medical history',
      allergies: 'No known allergies',
      currentMedications: 'None',
      insuranceProvider: 'Blue Cross Blue Shield',
      insurancePolicyNumber: 'BC123456789',
      emergencyContactName: 'Jane Doe',
      emergencyContactPhone: '+1234567891',
      emergencyContactRelationship: 'Spouse',
      status: 'active',
      notes: 'Patient is cooperative and follows treatment plans well.',
      createdAt: '2024-01-15T10:30:00Z',
      updatedAt: '2024-01-15T10:30:00Z',
    );
  }

  List<dynamic> _getMockVisits() {
    // Return mock visits data
    return [];
  }
}

class _SliverTabBarDelegate extends SliverPersistentHeaderDelegate {
  final TabBar _tabBar;

  _SliverTabBarDelegate(this._tabBar);

  @override
  double get minExtent => _tabBar.preferredSize.height;

  @override
  double get maxExtent => _tabBar.preferredSize.height;

  @override
  Widget build(BuildContext context, double shrinkOffset, bool overlapsContent) {
    return Container(
      color: Theme.of(context).colorScheme.surface,
      child: _tabBar,
    );
  }

  @override
  bool shouldRebuild(_SliverTabBarDelegate oldDelegate) {
    return false;
  }
}
