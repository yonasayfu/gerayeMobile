import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/analytics/analytics_service.dart';
import '../../../core/di/injection.dart';
import '../../../core/sync/background_sync_service.dart';
import '../../../core/sync/sync_service.dart';
import '../../../data/models/visit_service_model.dart';
import '../../../data/repositories/healthcare_repository.dart';
import '../../providers/visit_provider.dart';

import '../../../core/constants/app_constants.dart';

class VisitCheckOutPage extends ConsumerStatefulWidget {
  final String visitId;

  const VisitCheckOutPage({super.key, required this.visitId});

  @override
  ConsumerState<VisitCheckOutPage> createState() => _VisitCheckOutPageState();
}

class _VisitCheckOutPageState extends ConsumerState<VisitCheckOutPage> {
  final _treatmentController = TextEditingController();
  final _medicationsController = TextEditingController();
  final _notesController = TextEditingController();
  final _followUpController = TextEditingController();
  
  bool _isLoading = false;
  bool _followUpRequired = false;
  DateTime? _followUpDate;
  double _rating = 0;
  bool _initializedFromVisit = false;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final visitAsync = ref.watch(visitDetailProvider(widget.visitId));
    
    return Scaffold(
      appBar: AppBar(
        title: const Text('Check Out'),
        backgroundColor: theme.colorScheme.primary,
        foregroundColor: theme.colorScheme.onPrimary,
      ),
      body: visitAsync.when(
        data: (visit) {
          _hydrateFromVisit(visit);
          return SingleChildScrollView(
            padding: const EdgeInsets.all(AppConstants.defaultPadding),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildVisitSummary(context, visit),
                const SizedBox(height: 24),
                _buildTreatmentInfo(context),
                const SizedBox(height: 24),
                _buildMedicationsInfo(context),
                const SizedBox(height: 24),
                _buildFollowUpSection(context),
                const SizedBox(height: 24),
                _buildRatingSection(context),
                const SizedBox(height: 24),
                _buildNotesSection(context),
                const SizedBox(height: 32),
                _buildCheckOutButton(context, visit),
              ],
            ),
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, _) => Center(
          child: Padding(
            padding: const EdgeInsets.all(AppConstants.defaultPadding),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.error_outline, size: 48, color: Colors.redAccent),
                const SizedBox(height: 12),
                Text(
                  'Unable to load visit details',
                  style: theme.textTheme.titleMedium,
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 8),
                Text(
                  error.toString(),
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: theme.colorScheme.onSurface.withOpacity(0.6),
                  ),
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _hydrateFromVisit(VisitServiceModel visit) {
    if (_initializedFromVisit) {
      return;
    }

    _initializedFromVisit = true;

    if ((visit.treatmentProvided?.isNotEmpty ?? false) &&
        _treatmentController.text.isEmpty) {
      _treatmentController.text = visit.treatmentProvided!;
    }

    if ((visit.medicationsAdministered?.isNotEmpty ?? false) &&
        _medicationsController.text.isEmpty) {
      _medicationsController.text = visit.medicationsAdministered!;
    }

    if ((visit.serviceNotes?.isNotEmpty ?? false) &&
        _notesController.text.isEmpty) {
      _notesController.text = visit.serviceNotes!;
    }

    if ((visit.followUpNotes?.isNotEmpty ?? false) &&
        _followUpController.text.isEmpty) {
      _followUpController.text = visit.followUpNotes!;
    }

    final parsedFollowUpDate = visit.followUpDate != null && visit.followUpDate!.isNotEmpty
        ? DateTime.tryParse(visit.followUpDate!)
        : null;

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      setState(() {
        _followUpRequired = visit.followUpRequired;
        _followUpDate = parsedFollowUpDate ?? _followUpDate;
        _rating = visit.rating ?? _rating;
      });
    });
  }

  Widget _buildVisitSummary(BuildContext context, VisitServiceModel visit) {
    final theme = Theme.of(context);
    
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Visit Summary',
              style: theme.textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 16),
            _buildInfoRow('Patient', visit.patientName),
            _buildInfoRow('Service', visit.serviceName),
            if (visit.actualStartTime != null)
              _buildInfoRow('Check-in Time', visit.actualStartTime!),
            if (visit.actualDuration != null)
              _buildInfoRow('Duration', visit.durationDisplay),
            if (visit.visitLocation != null)
              _buildInfoRow('Location', visit.visitLocation!),
          ],
        ),
      ),
    );
  }

  Widget _buildTreatmentInfo(BuildContext context) {
    final theme = Theme.of(context);
    
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Treatment Provided',
          style: theme.textTheme.titleLarge?.copyWith(
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 16),
        TextFormField(
          controller: _treatmentController,
          decoration: const InputDecoration(
            labelText: 'Treatment Details',
            border: OutlineInputBorder(),
            hintText: 'Describe the treatment provided...',
          ),
          maxLines: 4,
        ),
      ],
    );
  }

  Widget _buildMedicationsInfo(BuildContext context) {
    final theme = Theme.of(context);
    
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Medications Administered',
          style: theme.textTheme.titleLarge?.copyWith(
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 16),
        TextFormField(
          controller: _medicationsController,
          decoration: const InputDecoration(
            labelText: 'Medications',
            border: OutlineInputBorder(),
            hintText: 'List medications given during visit...',
          ),
          maxLines: 3,
        ),
      ],
    );
  }

  Widget _buildFollowUpSection(BuildContext context) {
    final theme = Theme.of(context);
    
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Follow-up',
          style: theme.textTheme.titleLarge?.copyWith(
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 16),
        CheckboxListTile(
          title: const Text('Follow-up required'),
          value: _followUpRequired,
          onChanged: (value) => setState(() => _followUpRequired = value ?? false),
          controlAffinity: ListTileControlAffinity.leading,
        ),
        if (_followUpRequired) ...[
          const SizedBox(height: 16),
          InkWell(
            onTap: _selectFollowUpDate,
            child: InputDecorator(
              decoration: const InputDecoration(
                labelText: 'Follow-up Date',
                border: OutlineInputBorder(),
              ),
              child: Text(
                _followUpDate != null
                    ? '${_followUpDate!.day}/${_followUpDate!.month}/${_followUpDate!.year}'
                    : 'Select follow-up date',
              ),
            ),
          ),
          const SizedBox(height: 16),
          TextFormField(
            controller: _followUpController,
            decoration: const InputDecoration(
              labelText: 'Follow-up Notes',
              border: OutlineInputBorder(),
              hintText: 'Notes for follow-up visit...',
            ),
            maxLines: 2,
          ),
        ],
      ],
    );
  }

  Widget _buildRatingSection(BuildContext context) {
    final theme = Theme.of(context);
    
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Visit Rating',
          style: theme.textTheme.titleLarge?.copyWith(
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 16),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                Text(
                  'How would you rate this visit?',
                  style: theme.textTheme.bodyLarge,
                ),
                const SizedBox(height: 16),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: List.generate(5, (index) {
                    return IconButton(
                      onPressed: () => setState(() => _rating = index + 1.0),
                      icon: Icon(
                        index < _rating ? Icons.star : Icons.star_border,
                        color: Colors.amber,
                        size: 32,
                      ),
                    );
                  }),
                ),
                if (_rating > 0)
                  Text(
                    '${_rating.toInt()}/5 stars',
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: theme.colorScheme.onSurface.withOpacity(0.7),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildNotesSection(BuildContext context) {
    final theme = Theme.of(context);
    
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Additional Notes',
          style: theme.textTheme.titleLarge?.copyWith(
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 16),
        TextFormField(
          controller: _notesController,
          decoration: const InputDecoration(
            labelText: 'Notes',
            border: OutlineInputBorder(),
            hintText: 'Any additional notes about the visit...',
          ),
          maxLines: 4,
        ),
      ],
    );
  }

  Widget _buildCheckOutButton(BuildContext context, VisitServiceModel visit) {
    return SizedBox(
      width: double.infinity,
      child: ElevatedButton.icon(
        onPressed: _isLoading ? null : () => _performCheckOut(visit),
        icon: _isLoading
            ? const SizedBox(
                height: 20,
                width: 20,
                child: CircularProgressIndicator(strokeWidth: 2),
              )
            : const Icon(Icons.logout),
        label: Text(_isLoading ? 'Checking Out...' : 'Check Out'),
        style: ElevatedButton.styleFrom(
          padding: const EdgeInsets.symmetric(vertical: 16),
          backgroundColor: Colors.blue,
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

  void _selectFollowUpDate() async {
    final date = await showDatePicker(
      context: context,
      initialDate: _followUpDate ?? DateTime.now().add(const Duration(days: 7)),
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 365)),
    );
    
    if (date != null) {
      setState(() => _followUpDate = date);
    }
  }

  void _performCheckOut(VisitServiceModel visit) async {
    setState(() => _isLoading = true);

    try {
      final checkOutData = {
        // Server expects latitude/longitude and optional timestamp
        'latitude': 0.0,
        'longitude': 0.0,
        'timestamp': DateTime.now().toIso8601String(),
        // Additional client-side fields (ignored by server but kept locally)
        'treatment_provided': _treatmentController.text.isEmpty ? null : _treatmentController.text,
        'medications_administered': _medicationsController.text.isEmpty ? null : _medicationsController.text,
        'follow_up_required': _followUpRequired,
        'follow_up_date': _followUpRequired && _followUpDate != null ? _followUpDate!.toIso8601String() : null,
        'follow_up_notes': _followUpRequired ? _followUpController.text : null,
        'rating': _rating > 0 ? _rating : null,
        'service_notes': _notesController.text.isEmpty ? null : _notesController.text,
      };

      // Try online first via repository
      final repo = getIt<HealthcareRepository>();
      final analytics = getIt<AnalyticsService>();
      final visitId = visit.id;
      final result = await repo.checkOutVisit(visitId, checkOutData);

      await result.fold(
        (failure) async {
          // Fallback to offline queue
          final queue = getIt<OfflineQueueManager>();
          await queue.queueOfflineOperation(
            'visit_actions',
            SyncOperation.create,
            {
              'id': visitId,
              'action': 'check_out',
              ...checkOutData,
            },
          );
          analytics.logEvent('visit_check_out_queued', params: {'visit_id': visitId});
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text('No connection. Check-out queued for sync.'),
              ),
            );
          }
        },
        (visit) async {
          analytics.logEvent('visit_check_out', params: {'visit_id': visitId});
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text('Successfully checked out!'),
                backgroundColor: Colors.green,
              ),
            );
          }
        },
      );
      if (mounted) {
        for (final tab in VisitTab.values) {
          ref.invalidate(visitListProvider(tab));
        }
        ref.invalidate(visitDetailProvider(widget.visitId));
        Navigator.pop(context);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Check-out failed: ${e.toString()}'),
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
