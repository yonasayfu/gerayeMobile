import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/router/app_router.dart';
import '../../../data/models/patient_model.dart';
import '../../widgets/healthcare/patient_card.dart';
import '../../widgets/common/loading_widget.dart';
import '../../widgets/common/error_widget.dart';
import '../../widgets/common/search_bar.dart';

class PatientsPage extends ConsumerStatefulWidget {
  const PatientsPage({super.key});

  @override
  ConsumerState<PatientsPage> createState() => _PatientsPageState();
}

class _PatientsPageState extends ConsumerState<PatientsPage> {
  final TextEditingController _searchController = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  
  String _selectedStatus = 'all';
  String _sortBy = 'name';
  String _sortOrder = 'asc';

  @override
  void initState() {
    super.initState();
    _loadPatients();
    _scrollController.addListener(_onScroll);
  }

  @override
  void dispose() {
    _searchController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  void _loadPatients() {
    // Load patients from provider
    // ref.read(patientsProvider.notifier).loadPatients();
  }

  void _onScroll() {
    if (_scrollController.position.pixels >= 
        _scrollController.position.maxScrollExtent - 200) {
      // Load more patients
      // ref.read(patientsProvider.notifier).loadMorePatients();
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    
    return Scaffold(
      appBar: AppBar(
        title: const Text('Patients'),
        backgroundColor: theme.colorScheme.primary,
        foregroundColor: theme.colorScheme.onPrimary,
        actions: [
          IconButton(
            icon: const Icon(Icons.filter_list),
            onPressed: _showFilterDialog,
          ),
          IconButton(
            icon: const Icon(Icons.add),
            onPressed: () => AppNavigation.toPatientCreate(context),
          ),
        ],
      ),
      body: Column(
        children: [
          // Search and filters
          _buildSearchAndFilters(context),
          
          // Patients list
          Expanded(
            child: _buildPatientsList(context),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => AppNavigation.toPatientCreate(context),
        child: const Icon(Icons.person_add),
      ),
    );
  }

  Widget _buildSearchAndFilters(BuildContext context) {
    final theme = Theme.of(context);
    
    return Container(
      padding: const EdgeInsets.all(AppConstants.defaultPadding),
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        boxShadow: [
          BoxShadow(
            color: theme.colorScheme.shadow.withOpacity(0.1),
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        children: [
          // Search bar
          TextField(
            controller: _searchController,
            decoration: InputDecoration(
              hintText: 'Search patients...',
              prefixIcon: const Icon(Icons.search),
              suffixIcon: _searchController.text.isNotEmpty
                  ? IconButton(
                      icon: const Icon(Icons.clear),
                      onPressed: () {
                        _searchController.clear();
                        _performSearch();
                      },
                    )
                  : null,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide.none,
              ),
              filled: true,
              fillColor: theme.colorScheme.surfaceVariant.withOpacity(0.5),
            ),
            onChanged: (value) => _performSearch(),
          ),
          
          const SizedBox(height: 12),
          
          // Quick filters
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                _buildFilterChip('All', 'all'),
                const SizedBox(width: 8),
                _buildFilterChip('Active', 'active'),
                const SizedBox(width: 8),
                _buildFilterChip('Inactive', 'inactive'),
                const SizedBox(width: 8),
                _buildFilterChip('New Today', 'new_today'),
                const SizedBox(width: 8),
                _buildFilterChip('With Insurance', 'insured'),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFilterChip(String label, String value) {
    final theme = Theme.of(context);
    final isSelected = _selectedStatus == value;
    
    return FilterChip(
      label: Text(label),
      selected: isSelected,
      onSelected: (selected) {
        setState(() {
          _selectedStatus = selected ? value : 'all';
        });
        _performSearch();
      },
      backgroundColor: theme.colorScheme.surfaceVariant.withOpacity(0.5),
      selectedColor: theme.colorScheme.primary.withOpacity(0.2),
      checkmarkColor: theme.colorScheme.primary,
      labelStyle: TextStyle(
        color: isSelected ? theme.colorScheme.primary : null,
        fontWeight: isSelected ? FontWeight.w600 : null,
      ),
    );
  }

  Widget _buildPatientsList(BuildContext context) {
    // Mock data for demonstration
    final patients = _getMockPatients();
    
    if (patients.isEmpty) {
      return _buildEmptyState(context);
    }
    
    return RefreshIndicator(
      onRefresh: () async {
        _loadPatients();
      },
      child: ListView.builder(
        controller: _scrollController,
        padding: const EdgeInsets.all(8),
        itemCount: patients.length + 1, // +1 for loading indicator
        itemBuilder: (context, index) {
          if (index == patients.length) {
            return _buildLoadingIndicator();
          }
          
          final patient = patients[index];
          return PatientCard(
            patient: patient,
            onTap: () => AppNavigation.toPatientDetail(context, patient.id.toString()),
            onCall: () => _callPatient(patient),
            onMessage: () => _messagePatient(patient),
          );
        },
      ),
    );
  }

  Widget _buildEmptyState(BuildContext context) {
    final theme = Theme.of(context);
    
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.people_outline,
            size: 64,
            color: theme.colorScheme.onSurface.withOpacity(0.4),
          ),
          const SizedBox(height: 16),
          Text(
            'No patients found',
            style: theme.textTheme.titleLarge?.copyWith(
              color: theme.colorScheme.onSurface.withOpacity(0.6),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Add your first patient to get started',
            style: theme.textTheme.bodyMedium?.copyWith(
              color: theme.colorScheme.onSurface.withOpacity(0.5),
            ),
          ),
          const SizedBox(height: 24),
          ElevatedButton.icon(
            onPressed: () => AppNavigation.toPatientCreate(context),
            icon: const Icon(Icons.person_add),
            label: const Text('Add Patient'),
          ),
        ],
      ),
    );
  }

  Widget _buildLoadingIndicator() {
    return const Padding(
      padding: EdgeInsets.all(16),
      child: Center(
        child: CircularProgressIndicator(),
      ),
    );
  }

  void _performSearch() {
    // Implement search logic
    // ref.read(patientsProvider.notifier).searchPatients(
    //   query: _searchController.text,
    //   status: _selectedStatus,
    //   sortBy: _sortBy,
    //   sortOrder: _sortOrder,
    // );
  }

  void _showFilterDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Filter & Sort'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Sort by',
              style: Theme.of(context).textTheme.titleSmall,
            ),
            const SizedBox(height: 8),
            DropdownButtonFormField<String>(
              value: _sortBy,
              decoration: const InputDecoration(
                border: OutlineInputBorder(),
                contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              ),
              items: const [
                DropdownMenuItem(value: 'name', child: Text('Name')),
                DropdownMenuItem(value: 'created_at', child: Text('Date Added')),
                DropdownMenuItem(value: 'last_visit', child: Text('Last Visit')),
                DropdownMenuItem(value: 'age', child: Text('Age')),
              ],
              onChanged: (value) {
                setState(() {
                  _sortBy = value!;
                });
              },
            ),
            const SizedBox(height: 16),
            Text(
              'Order',
              style: Theme.of(context).textTheme.titleSmall,
            ),
            const SizedBox(height: 8),
            DropdownButtonFormField<String>(
              value: _sortOrder,
              decoration: const InputDecoration(
                border: OutlineInputBorder(),
                contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              ),
              items: const [
                DropdownMenuItem(value: 'asc', child: Text('Ascending')),
                DropdownMenuItem(value: 'desc', child: Text('Descending')),
              ],
              onChanged: (value) {
                setState(() {
                  _sortOrder = value!;
                });
              },
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              _performSearch();
            },
            child: const Text('Apply'),
          ),
        ],
      ),
    );
  }

  void _callPatient(PatientModel patient) {
    if (patient.phoneNumber != null) {
      // Implement phone call functionality
      // launch('tel:${patient.phoneNumber}');
    }
  }

  void _messagePatient(PatientModel patient) {
    // Navigate to chat with patient
    // AppNavigation.toChat(context, patient.id.toString(), userName: patient.fullName);
  }

  List<PatientModel> _getMockPatients() {
    // Mock data for demonstration
    return [
      PatientModel(
        id: 1,
        fullName: 'John Doe',
        email: 'john.doe@email.com',
        phoneNumber: '+1234567890',
        dateOfBirth: '1985-06-15',
        gender: 'male',
        address: '123 Main St',
        city: 'New York',
        bloodType: 'O+',
        height: 175.0,
        weight: 70.0,
        status: 'active',
        createdAt: '2024-01-15T10:30:00Z',
        updatedAt: '2024-01-15T10:30:00Z',
      ),
      PatientModel(
        id: 2,
        fullName: 'Jane Smith',
        email: 'jane.smith@email.com',
        phoneNumber: '+1234567891',
        dateOfBirth: '1990-03-22',
        gender: 'female',
        address: '456 Oak Ave',
        city: 'Los Angeles',
        bloodType: 'A+',
        height: 165.0,
        weight: 60.0,
        status: 'active',
        createdAt: '2024-01-14T14:20:00Z',
        updatedAt: '2024-01-14T14:20:00Z',
      ),
      PatientModel(
        id: 3,
        fullName: 'Robert Johnson',
        email: 'robert.j@email.com',
        phoneNumber: '+1234567892',
        dateOfBirth: '1978-11-08',
        gender: 'male',
        address: '789 Pine St',
        city: 'Chicago',
        bloodType: 'B+',
        height: 180.0,
        weight: 85.0,
        status: 'active',
        createdAt: '2024-01-13T09:15:00Z',
        updatedAt: '2024-01-13T09:15:00Z',
      ),
    ];
  }
}
