import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/analytics/analytics_service.dart';
import '../../../core/di/injection.dart';
import '../../../core/sync/background_sync_service.dart';
import '../../../core/sync/sync_service.dart';
import '../../../data/repositories/healthcare_repository.dart';

import '../../../core/constants/app_constants.dart';

class VisitCheckInPage extends ConsumerStatefulWidget {
  final String visitId;

  const VisitCheckInPage({super.key, required this.visitId});

  @override
  ConsumerState<VisitCheckInPage> createState() => _VisitCheckInPageState();
}

class _VisitCheckInPageState extends ConsumerState<VisitCheckInPage> {
  final _notesController = TextEditingController();
  bool _isLoading = false;
  String? _currentLocation;

  @override
  void initState() {
    super.initState();
    _getCurrentLocation();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    
    return Scaffold(
      appBar: AppBar(
        title: const Text('Check In'),
        backgroundColor: theme.colorScheme.primary,
        foregroundColor: theme.colorScheme.onPrimary,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(AppConstants.defaultPadding),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildVisitInfo(context),
            const SizedBox(height: 24),
            _buildLocationInfo(context),
            const SizedBox(height: 24),
            _buildCheckInNotes(context),
            const SizedBox(height: 32),
            _buildCheckInButton(context),
          ],
        ),
      ),
    );
  }

  Widget _buildVisitInfo(BuildContext context) {
    final theme = Theme.of(context);
    
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Visit Information',
              style: theme.textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 16),
            _buildInfoRow('Patient', 'John Doe'),
            _buildInfoRow('Service', 'General Consultation'),
            _buildInfoRow('Scheduled Time', '09:00 - 10:00'),
            _buildInfoRow('Assigned Staff', 'Dr. Smith'),
          ],
        ),
      ),
    );
  }

  Widget _buildLocationInfo(BuildContext context) {
    final theme = Theme.of(context);
    
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Location Information',
              style: theme.textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Icon(
                  Icons.location_on,
                  color: theme.colorScheme.primary,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    _currentLocation ?? 'Getting location...',
                    style: theme.textTheme.bodyMedium,
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.refresh),
                  onPressed: _getCurrentLocation,
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              'Current time: ${DateTime.now().toString().substring(0, 16)}',
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurface.withOpacity(0.6),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCheckInNotes(BuildContext context) {
    final theme = Theme.of(context);
    
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Check-in Notes',
          style: theme.textTheme.titleLarge?.copyWith(
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 16),
        TextFormField(
          controller: _notesController,
          decoration: const InputDecoration(
            labelText: 'Notes (Optional)',
            border: OutlineInputBorder(),
            hintText: 'Add any notes about the check-in...',
          ),
          maxLines: 4,
        ),
      ],
    );
  }

  Widget _buildCheckInButton(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      child: ElevatedButton.icon(
        onPressed: _isLoading ? null : _performCheckIn,
        icon: _isLoading
            ? const SizedBox(
                height: 20,
                width: 20,
                child: CircularProgressIndicator(strokeWidth: 2),
              )
            : const Icon(Icons.login),
        label: Text(_isLoading ? 'Checking In...' : 'Check In'),
        style: ElevatedButton.styleFrom(
          padding: const EdgeInsets.symmetric(vertical: 16),
          backgroundColor: Colors.green,
          foregroundColor: Colors.white,
        ),
      ),
    );
  }

  Widget _buildInfoRow(String label, String value) {
    final theme = Theme.of(context);
    
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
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

  void _getCurrentLocation() async {
    setState(() => _currentLocation = 'Getting location...');
    
    try {
      // Simulate getting location
      await Future.delayed(const Duration(seconds: 2));
      setState(() => _currentLocation = 'Geraye Healthcare Clinic, Room 101');
    } catch (e) {
      setState(() => _currentLocation = 'Unable to get location');
    }
  }

  void _performCheckIn() async {
    setState(() => _isLoading = true);

    try {
      final checkInData = {
        // Server expects latitude/longitude and optional timestamp
        'latitude': 0.0,
        'longitude': 0.0,
        'timestamp': DateTime.now().toIso8601String(),
        // Additional client-side fields (ignored by server but kept locally)
        'check_in_location': _currentLocation,
        'check_in_notes': _notesController.text.isEmpty ? null : _notesController.text,
      };

      // Try online first via repository
      final repo = getIt<HealthcareRepository>();
      final analytics = getIt<AnalyticsService>();
      final visitId = int.tryParse(widget.visitId) ?? 0;
      final result = await repo.checkInVisit(visitId, checkInData);

      await result.fold(
        (failure) async {
          // Fallback to offline queue
          final queue = getIt<OfflineQueueManager>();
          await queue.queueOfflineOperation(
            'visit_actions',
            SyncOperation.create,
            {
              'id': visitId,
              'action': 'check_in',
              ...checkInData,
            },
          );
          analytics.logEvent('visit_check_in_queued', params: {'visit_id': visitId});
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text('No connection. Check-in queued for sync.'),
              ),
            );
          }
        },
        (visit) async {
          analytics.logEvent('visit_check_in', params: {'visit_id': visitId});
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text('Successfully checked in!'),
                backgroundColor: Colors.green,
              ),
            );
          }
        },
      );

      if (mounted) {
        Navigator.pop(context);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Check-in failed: ${e.toString()}'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }
}
