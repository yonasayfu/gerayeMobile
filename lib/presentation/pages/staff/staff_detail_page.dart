import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/router/app_router.dart';
import '../../../data/models/staff_model.dart';
import '../../providers/staff_provider.dart';
import '../../widgets/common/loading_widget.dart';
import '../../widgets/common/error_widget.dart';

class StaffDetailPage extends ConsumerStatefulWidget {
  final String staffId;

  const StaffDetailPage({super.key, required this.staffId});

  @override
  ConsumerState<StaffDetailPage> createState() => _StaffDetailPageState();
}

class _StaffDetailPageState extends ConsumerState<StaffDetailPage> {
  bool _isUpdatingAvailability = false;

  @override
  Widget build(BuildContext context) {
    final staffAsync = ref.watch(staffDetailProvider(widget.staffId));

    return staffAsync.when(
      data: (staff) => _buildContent(context, staff),
      loading: () => const Scaffold(
        body: Center(child: LoadingWidget(message: 'Loading staff...')),
      ),
      error: (error, _) => Scaffold(
        appBar: AppBar(title: const Text('Staff Details')),
        body: CustomErrorWidget(
          message: error.toString(),
          onRetry: () => ref.refresh(staffDetailProvider(widget.staffId)),
        ),
      ),
    );
  }

  Widget _buildContent(BuildContext context, StaffModel staff) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: Text(staff.displayName),
        actions: [
          IconButton(
            icon: const Icon(Icons.schedule),
            onPressed: () => AppNavigation.toStaffSchedule(context, staff.id.toString()),
          ),
          PopupMenuButton<String>(
            onSelected: (value) => _handleAvailabilityChange(context, staff, value),
            itemBuilder: (context) => [
              const PopupMenuItem(value: 'available', child: Text('Set Available')),
              const PopupMenuItem(value: 'busy', child: Text('Set Busy')),
              const PopupMenuItem(value: 'offline', child: Text('Set Offline')),
              const PopupMenuItem(value: 'emergency', child: Text('Set Emergency')),
            ],
            enabled: !_isUpdatingAvailability,
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(AppConstants.defaultPadding),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildHeader(context, staff),
            const SizedBox(height: 24),
            _buildSection(
              context,
              title: 'Contact',
              children: [
                _buildRow(context, 'Email', staff.email.isNotEmpty ? staff.email : 'Not provided'),
                _buildRow(context, 'Phone', staff.phone ?? 'Not provided'),
              ],
            ),
            const SizedBox(height: 24),
            _buildSection(
              context,
              title: 'Professional Details',
              children: [
                _buildRow(context, 'Specialization', staff.specialization),
                if (staff.department != null && staff.department!.isNotEmpty)
                  _buildRow(context, 'Department', staff.department!),
                _buildRow(context, 'Status', staff.status.toUpperCase()),
                _buildRow(context, 'Availability', staff.availabilityStatusDisplay),
                if (staff.hourlyRate != null)
                  _buildRow(context, 'Hourly Rate', staff.hourlyRateDisplay),
                if (staff.hireDate != null)
                  _buildRow(context, 'Hire Date', staff.hireDate!),
                _buildRow(context, 'Experience', staff.experienceDisplay),
              ],
            ),
            const SizedBox(height: 24),
            _buildSection(
              context,
              title: 'Performance',
              children: [
                _buildRow(context, 'Patients Assigned', '${staff.totalPatientsAssigned}'),
                _buildRow(context, 'Visits Completed', '${staff.completedVisits}'),
                _buildRow(
                  context,
                  'Completion Rate',
                  '${staff.completionRate.toStringAsFixed(1)}%',
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _handleAvailabilityChange(
    BuildContext context,
    StaffModel staff,
    String availability,
  ) async {
    setState(() => _isUpdatingAvailability = true);

    try {
      await ref.read(staffListProvider.notifier).updateAvailability(
            staffId: staff.id,
            availability: availability,
          );
      ref.invalidate(staffDetailProvider(widget.staffId));

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Availability updated to ${availability.toUpperCase()}'),
          backgroundColor: Colors.green,
        ),
      );
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(error.toString())),
      );
    } finally {
      if (mounted) {
        setState(() => _isUpdatingAvailability = false);
      }
    }
  }

  Widget _buildHeader(BuildContext context, StaffModel staff) {
    final theme = Theme.of(context);

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Row(
          children: [
            CircleAvatar(
              radius: 40,
              backgroundColor: theme.colorScheme.primary.withOpacity(0.1),
              child: Text(
                staff.initials,
                style: TextStyle(
                  color: theme.colorScheme.primary,
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            const SizedBox(width: 20),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    staff.displayName,
                    style: theme.textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    staff.specialization,
                    style: theme.textTheme.titleMedium?.copyWith(
                      color: theme.colorScheme.onSurface.withOpacity(0.7),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(
                      color: staff.isAvailable
                          ? Colors.green.withOpacity(0.1)
                          : Colors.grey.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      staff.availabilityStatusDisplay.toUpperCase(),
                      style: TextStyle(
                        color: staff.isAvailable ? Colors.green : Colors.grey,
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSection(
    BuildContext context, {
    required String title,
    required List<Widget> children,
  }) {
    final theme = Theme.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 12),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: children,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildRow(BuildContext context, String label, String value) {
    final theme = Theme.of(context);

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 140,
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
}
