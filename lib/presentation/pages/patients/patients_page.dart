import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/router/app_router.dart';
import '../../../data/models/patient_model.dart';
import '../../providers/patient_provider.dart';
import '../../providers/persona_provider.dart';
import '../../widgets/common/error_widget.dart';
import '../../widgets/common/loading_widget.dart';
import '../../widgets/common/role_restricted_banner.dart';
import '../../widgets/healthcare/patient_card.dart';

class PatientsPage extends ConsumerStatefulWidget {
  const PatientsPage({super.key});

  @override
  ConsumerState<PatientsPage> createState() => _PatientsPageState();
}

class _PatientsPageState extends ConsumerState<PatientsPage> {
  final TextEditingController _searchController = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  Timer? _searchDebounce;
  
  String _selectedStatus = 'all';
  String _sortBy = 'name';
  String _sortOrder = 'asc';

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
    WidgetsBinding.instance.addPostFrameCallback((_) => _loadPatients());
  }

  @override
  void dispose() {
    _searchDebounce?.cancel();
    _searchController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  void _loadPatients({bool refresh = false}) {
    ref.read(patientListProvider.notifier).loadPatients(refresh: refresh);
  }

  void _onScroll() {
    if (_scrollController.position.pixels >= 
        _scrollController.position.maxScrollExtent - 200) {
      final state = ref.read(patientListProvider);
      if (!state.isLoading && !state.isLoadingMore && state.hasMore) {
        ref.read(patientListProvider.notifier).loadMore();
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final patientsState = ref.watch(patientListProvider);
    final persona = ref.watch(mobilePersonaProvider);
    final canManagePatients = persona != MobilePersona.patient;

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
            icon: Icon(canManagePatients ? Icons.add : Icons.lock_outline),
            tooltip: canManagePatients
                ? 'Add patient'
                : 'Requires staff permissions',
            onPressed: canManagePatients
                ? () => AppNavigation.toPatientCreate(context)
                : () => _showRestrictedMessage(
                      context,
                      'Your role has read-only access. Contact an administrator to add new patients.',
                    ),
          ),
        ],
      ),
      body: Column(
        children: [
          if (!canManagePatients)
            const RoleRestrictedBanner(
              message:
                  'Patient accounts can review records but cannot register or edit other patients. Reach out to your care coordinator for changes.',
            ),
          // Search and filters
          _buildSearchAndFilters(context),

          // Patients list
          Expanded(
            child: _buildPatientsList(context, patientsState),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: canManagePatients
            ? () => AppNavigation.toPatientCreate(context)
            : () => _showRestrictedMessage(
                  context,
                  'You need staff permissions to create patients.',
                ),
        backgroundColor: canManagePatients
            ? theme.colorScheme.primary
            : theme.colorScheme.surfaceVariant,
        foregroundColor: canManagePatients
            ? theme.colorScheme.onPrimary
            : theme.colorScheme.onSurfaceVariant,
        child: Icon(
          canManagePatients ? Icons.person_add : Icons.lock_outline,
        ),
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
        ref.read(patientListProvider.notifier).updateStatus(_selectedStatus);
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

  Widget _buildPatientsList(BuildContext context, PatientListState state) {
    if (state.isInitialLoad) {
      return const LoadingWidget(message: 'Loading patients...');
    }

    if (state.error != null && state.patients.isEmpty) {
      return CustomErrorWidget(
        message: state.error!,
        onRetry: () => _loadPatients(refresh: true),
      );
    }

    if (state.showEmpty) {
      return _buildEmptyState(context);
    }
    
    return RefreshIndicator(
      onRefresh: () async {
        await ref.read(patientListProvider.notifier).refresh();
      },
      child: ListView.builder(
        controller: _scrollController,
        padding: const EdgeInsets.all(8),
        itemCount: state.patients.length + (state.isLoadingMore ? 1 : 0),
        itemBuilder: (context, index) {
          if (index >= state.patients.length) {
            return _buildLoadingIndicator();
          }
          
          final patient = state.patients[index];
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
    _searchDebounce?.cancel();
    _searchDebounce = Timer(const Duration(milliseconds: 400), () {
      ref
          .read(patientListProvider.notifier)
          .updateSearch(_searchController.text);
    });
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
              ref.read(patientListProvider.notifier).updateSort(
                    sortBy: _sortBy,
                    sortOrder: _sortOrder,
                  );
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

  void _showRestrictedMessage(BuildContext context, String message) {
    final messenger = ScaffoldMessenger.of(context);
    messenger.hideCurrentSnackBar();
    messenger.showSnackBar(
      SnackBar(
        content: Text(message),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }
}
