import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/router/app_router.dart';
import '../../widgets/healthcare/staff_card.dart';
import '../../widgets/common/loading_widget.dart';
import '../../widgets/common/error_widget.dart';
import '../../providers/staff_provider.dart';
import '../../../data/models/staff_model.dart';

class StaffPage extends ConsumerStatefulWidget {
  const StaffPage({super.key});

  @override
  ConsumerState<StaffPage> createState() => _StaffPageState();
}

class _StaffPageState extends ConsumerState<StaffPage> {
  final TextEditingController _searchController = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  
  String _selectedSpecialization = 'all';
  String _selectedStatus = 'all';
  String _selectedAvailability = 'all';

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
  }

  @override
  void dispose() {
    _scrollController.removeListener(_onScroll);
    _scrollController.dispose();
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    
    return Scaffold(
      appBar: AppBar(
        title: const Text('Staff'),
        backgroundColor: theme.colorScheme.primary,
        foregroundColor: theme.colorScheme.onPrimary,
        actions: [
          IconButton(
            icon: const Icon(Icons.filter_list),
            onPressed: _showFilterDialog,
          ),
          IconButton(
            icon: const Icon(Icons.schedule),
            onPressed: () => AppNavigation.toMySchedule(context),
          ),
        ],
      ),
      body: Column(
        children: [
          _buildSearchAndFilters(context),
          Expanded(
            child: _buildStaffList(context),
          ),
        ],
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
          TextField(
            controller: _searchController,
            decoration: InputDecoration(
              hintText: 'Search staff...',
              prefixIcon: const Icon(Icons.search),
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
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                _buildFilterChip('All', 'all'),
                const SizedBox(width: 8),
                _buildFilterChip('Available', 'available'),
                const SizedBox(width: 8),
                _buildFilterChip('Busy', 'busy'),
                const SizedBox(width: 8),
                _buildFilterChip('Doctors', 'doctor'),
                const SizedBox(width: 8),
                _buildFilterChip('Nurses', 'nurse'),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFilterChip(String label, String value) {
    final theme = Theme.of(context);
    final isSelected = _selectedAvailability == value || _selectedSpecialization == value;
    
    return FilterChip(
      label: Text(label),
      selected: isSelected,
      onSelected: (selected) {
        setState(() {
          if (value == 'available' || value == 'busy' || value == 'offline') {
            _selectedAvailability = selected ? value : 'all';
          } else if (value == 'doctor' || value == 'nurse' || value == 'therapist') {
            _selectedSpecialization = selected ? value : 'all';
          } else {
            _selectedAvailability = 'all';
            _selectedSpecialization = 'all';
          }
        });
        _applyFilters();
      },
      backgroundColor: theme.colorScheme.surfaceVariant.withOpacity(0.5),
      selectedColor: theme.colorScheme.primary.withOpacity(0.2),
      checkmarkColor: theme.colorScheme.primary,
    );
  }

  Widget _buildStaffList(BuildContext context) {
    final state = ref.watch(staffListProvider);

    if (state.isInitialLoad) {
      return const LoadingWidget(message: 'Loading staff...');
    }

    if (state.error != null && state.staff.isEmpty) {
      return CustomErrorWidget(
        message: state.error!,
        onRetry: () => ref.read(staffListProvider.notifier).load(refresh: true),
      );
    }

    if (state.showEmpty) {
      return _buildEmptyState(context);
    }

    return RefreshIndicator(
      onRefresh: () => ref.read(staffListProvider.notifier).refresh(),
      child: ListView.builder(
        controller: _scrollController,
        padding: const EdgeInsets.all(8),
        itemCount: state.staff.length,
        itemBuilder: (context, index) {
          final staffMember = state.staff[index];
          return StaffCard(
            staff: staffMember,
            onTap: () => AppNavigation.toStaffDetail(context, staffMember.id.toString()),
            onCall: () => _callStaff(staffMember),
            onMessage: () => _messageStaff(staffMember),
            onSchedule: () => _viewSchedule(staffMember),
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
            'No staff found',
            style: theme.textTheme.titleLarge?.copyWith(
              color: theme.colorScheme.onSurface.withOpacity(0.6),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Try adjusting your search or filters',
            style: theme.textTheme.bodyMedium?.copyWith(
              color: theme.colorScheme.onSurface.withOpacity(0.5),
            ),
          ),
        ],
      ),
    );
  }

  void _showFilterDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Filter Staff'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Specialization',
              style: Theme.of(context).textTheme.titleSmall,
            ),
            const SizedBox(height: 8),
            DropdownButtonFormField<String>(
              value: _selectedSpecialization,
              decoration: const InputDecoration(
                border: OutlineInputBorder(),
                contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              ),
              items: const [
                DropdownMenuItem(value: 'all', child: Text('All Specializations')),
                DropdownMenuItem(value: 'doctor', child: Text('Doctor')),
                DropdownMenuItem(value: 'nurse', child: Text('Nurse')),
                DropdownMenuItem(value: 'therapist', child: Text('Therapist')),
              ],
              onChanged: (value) => setState(() => _selectedSpecialization = value!),
            ),
            const SizedBox(height: 16),
            Text(
              'Availability',
              style: Theme.of(context).textTheme.titleSmall,
            ),
            const SizedBox(height: 8),
            DropdownButtonFormField<String>(
              value: _selectedAvailability,
              decoration: const InputDecoration(
                border: OutlineInputBorder(),
                contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              ),
              items: const [
                DropdownMenuItem(value: 'all', child: Text('All')),
                DropdownMenuItem(value: 'available', child: Text('Available')),
                DropdownMenuItem(value: 'busy', child: Text('Busy')),
                DropdownMenuItem(value: 'offline', child: Text('Offline')),
              ],
              onChanged: (value) => setState(() => _selectedAvailability = value!),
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
              _applyFilters();
            },
            child: const Text('Apply'),
          ),
        ],
      ),
    );
  }

  void _onScroll() {
    final provider = ref.read(staffListProvider);
    if (_scrollController.position.pixels >=
            _scrollController.position.maxScrollExtent - 200 &&
        !provider.isLoading &&
        !provider.isRefreshing &&
        provider.hasMore) {
      ref.read(staffListProvider.notifier).load();
    }
  }

  void _performSearch() {
    ref.read(staffListProvider.notifier).updateSearch(_searchController.text);
  }

  void _applyFilters() {
    ref.read(staffListProvider.notifier).updateFilters(
          specialization: _selectedSpecialization,
          status: _selectedStatus,
          availability: _selectedAvailability,
        );
  }

  void _callStaff(StaffModel staff) {
    if (staff.phone == null || staff.phone!.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('No phone number available for this staff member.')),
      );
      return;
    }
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Call ${staff.phone} from your dialer.')),
    );
  }

  void _messageStaff(StaffModel staff) {
    if (staff.userId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Messaging is not available for this staff profile.')),
      );
      return;
    }
    AppNavigation.toChat(
      context,
      staff.userId!.toString(),
      conversationName: staff.user?.name ?? staff.displayName,
    );
  }

  void _viewSchedule(StaffModel staff) {
    AppNavigation.toStaffSchedule(context, staff.id.toString());
  }
}
