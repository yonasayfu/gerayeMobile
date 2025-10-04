import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../providers/visit_provider.dart';
import '../../providers/persona_provider.dart';
import '../../widgets/healthcare/visit_card.dart';
import '../../../data/models/visit_service_model.dart';
import '../../../core/router/app_router.dart';

class VisitDetailPage extends ConsumerWidget {
  final String visitId;

  const VisitDetailPage({super.key, required this.visitId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final persona = ref.watch(mobilePersonaProvider);
    final visitAsync = ref.watch(visitDetailProvider(visitId));

    return Scaffold(
      appBar: AppBar(title: const Text('Visit Details')),
      body: visitAsync.when(
        data: (visit) => _VisitDetailContent(visit: visit, persona: persona),
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, _) => _VisitDetailError(message: error.toString()),
      ),
      floatingActionButton: visitAsync.maybeWhen(
        data: (visit) => _buildFab(context, visit, persona),
        orElse: () => null,
      ),
    );
  }

  Widget? _buildFab(BuildContext context, VisitServiceModel visit, MobilePersona persona) {
    final showActions = persona != MobilePersona.patient;
    if (!showActions) return null;

    if (visit.isScheduled || visit.isInProgress) {
      return FloatingActionButton.extended(
        onPressed: () => _handlePrimaryAction(context, visit),
        icon: Icon(visit.isCheckedIn ? Icons.logout : Icons.login),
        label: Text(visit.isCheckedIn ? 'Check Out' : 'Check In'),
      );
    }
    return null;
  }

  void _handlePrimaryAction(BuildContext context, VisitServiceModel visit) {
    if (visit.isCheckedIn) {
      AppNavigation.toVisitCheckOut(context, visit.id.toString());
    } else {
      AppNavigation.toVisitCheckIn(context, visit.id.toString());
    }
  }
}

class _VisitDetailContent extends StatelessWidget {
  final VisitServiceModel visit;
  final MobilePersona persona;

  const _VisitDetailContent({required this.visit, required this.persona});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        VisitCard(
          visit: visit,
          showActions: persona != MobilePersona.patient,
          isCompact: true,
        ),
        const SizedBox(height: 16),
        _Section(
          title: 'Schedule',
          children: [
            _SectionRow(label: 'Date', value: visit.visitDate),
            if (visit.scheduledStartTime != null)
              _SectionRow(label: 'Scheduled Start', value: visit.scheduledStartTime!),
            if (visit.scheduledEndTime != null)
              _SectionRow(label: 'Scheduled End', value: visit.scheduledEndTime!),
            if (visit.actualStartTime != null)
              _SectionRow(label: 'Actual Start', value: visit.actualStartTime!),
            if (visit.actualEndTime != null)
              _SectionRow(label: 'Actual End', value: visit.actualEndTime!),
          ],
        ),
        if (visit.patient != null) ...[
          const SizedBox(height: 16),
          _Section(
            title: 'Patient',
            children: [
              _SectionRow(label: 'Name', value: visit.patientName),
              if (visit.patient!.phoneNumber != null)
                _SectionRow(label: 'Phone', value: visit.patient!.phoneNumber!),
              if (visit.patient!.city != null)
                _SectionRow(label: 'City', value: visit.patient!.city!),
            ],
          ),
        ],
        if (visit.assignedStaff != null) ...[
          const SizedBox(height: 16),
          _Section(
            title: 'Assigned Staff',
            children: [
              _SectionRow(label: 'Name', value: visit.staffName),
              _SectionRow(label: 'Status', value: visit.assignedStaff!.isActive ? 'Active' : 'Inactive'),
            ],
          ),
        ],
        const SizedBox(height: 16),
        _Section(
          title: 'Service Details',
          children: [
            _SectionRow(label: 'Type', value: visit.serviceType),
            _SectionRow(label: 'Priority', value: visit.priorityDisplay),
            _SectionRow(label: 'Status', value: visit.statusDisplay),
            if (visit.serviceNotes != null && visit.serviceNotes!.isNotEmpty)
              _SectionRow(label: 'Notes', value: visit.serviceNotes!),
          ],
        ),
        if (visit.visitLocation != null) ...[
          const SizedBox(height: 16),
          _Section(
            title: 'Location',
            children: [
              _SectionRow(label: 'Visit Location', value: visit.visitLocation!),
              if (visit.checkInLocation != null)
                _SectionRow(label: 'Check-in Location', value: visit.checkInLocation!),
              if (visit.checkOutLocation != null)
                _SectionRow(label: 'Check-out Location', value: visit.checkOutLocation!),
            ],
          ),
        ],
      ],
    );
  }
}

class _Section extends StatelessWidget {
  final String title;
  final List<Widget> children;

  const _Section({required this.title, required this.children});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title, style: theme.textTheme.titleMedium),
            const SizedBox(height: 12),
            ...children,
          ],
        ),
      ),
    );
  }
}

class _SectionRow extends StatelessWidget {
  final String label;
  final String value;

  const _SectionRow({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 140,
            child: Text(
              label,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: theme.textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w600),
            ),
          ),
        ],
      ),
    );
  }
}

class _VisitDetailError extends StatelessWidget {
  final String message;

  const _VisitDetailError({required this.message});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.error_outline, size: 48, color: Colors.redAccent),
            const SizedBox(height: 16),
            Text(
              'Unable to load visit details',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 8),
            Text(
              message,
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}
