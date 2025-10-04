import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../providers/auth_provider.dart';
import '../../providers/persona_provider.dart';
import '../../providers/patient_provider.dart';
import '../../../domain/entities/user.dart';
import '../../../data/models/patient_model.dart';

class ProfilePage extends ConsumerWidget {
  const ProfilePage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final authState = ref.watch(authProvider);
    final persona = ref.watch(mobilePersonaProvider);
    final user = authState.user;

    if (user == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Profile')),
        body: const Center(
          child: Text('Sign in to view your profile information'),
        ),
      );
    }

    final patientProfile = ref.watch(patientProfileProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Profile')),
      body: RefreshIndicator(
        onRefresh: () async {
          if (persona == MobilePersona.patient) {
            await ref.refresh(patientProfileProvider.future);
          }
        },
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            _ProfileHeader(user: user, persona: persona),
            const SizedBox(height: 16),
            if (persona == MobilePersona.patient)
              patientProfile.when(
                data: (patient) => _PatientDetailsCard(patient: patient),
                loading: () => const _LoadingCard(label: 'Loading patient profile...'),
                error: (error, _) => _ErrorCard(message: error.toString()),
              ),
            if (persona == MobilePersona.doctor || persona == MobilePersona.nurse)
              _StaffDetailsCard(user: user),
          ],
        ),
      ),
    );
  }
}

class _ProfileHeader extends StatelessWidget {
  final User user;
  final MobilePersona persona;

  const _ProfileHeader({required this.user, required this.persona});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            CircleAvatar(
              radius: 32,
              child: Text(user.initials),
            ),
            const SizedBox(height: 16),
            Text(
              user.displayName,
              style: theme.textTheme.titleLarge,
            ),
            const SizedBox(height: 4),
            Text(
              user.email,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                Chip(
                  label: Text('Persona: ${persona.name}'),
                ),
                ...user.roles.map((role) => Chip(label: Text(role))).toList(),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _PatientDetailsCard extends StatelessWidget {
  final PatientModel? patient;

  const _PatientDetailsCard({required this.patient});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    if (patient == null) {
      return Card(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Patient Profile',
                style: theme.textTheme.titleMedium,
              ),
              const SizedBox(height: 8),
              Text(
                'We couldn\'t load your patient record. Try again later or contact support.',
                style: theme.textTheme.bodyMedium,
              ),
            ],
          ),
        ),
      );
    }

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Patient Profile',
              style: theme.textTheme.titleMedium,
            ),
            const SizedBox(height: 12),
            _ProfileRow(label: 'Patient ID', value: patient!.id.toString()),
            _ProfileRow(label: 'Status', value: patient!.status ?? 'Unknown'),
            if (patient!.phoneNumber != null)
              _ProfileRow(label: 'Phone', value: patient!.phoneNumber!),
            if (patient!.city != null)
              _ProfileRow(label: 'City', value: patient!.city!),
          ],
        ),
      ),
    );
  }
}

class _StaffDetailsCard extends StatelessWidget {
  final User user;

  const _StaffDetailsCard({required this.user});

  @override
  Widget build(BuildContext context) {
    final staff = user.staff;
    if (staff == null) return const SizedBox.shrink();

    final theme = Theme.of(context);

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Staff Details',
              style: theme.textTheme.titleMedium,
            ),
            const SizedBox(height: 12),
            _ProfileRow(label: 'Position', value: staff.displayPosition),
            _ProfileRow(label: 'Department', value: staff.displayDepartment),
            _ProfileRow(label: 'Status', value: staff.isActive ? 'Active' : 'Inactive'),
          ],
        ),
      ),
    );
  }
}

class _ProfileRow extends StatelessWidget {
  final String label;
  final String value;

  const _ProfileRow({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4.0),
      child: Row(
        children: [
          Expanded(
            flex: 2,
            child: Text(
              label,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ),
          Expanded(
            flex: 3,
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

class _LoadingCard extends StatelessWidget {
  final String label;

  const _LoadingCard({required this.label});

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Row(
          children: [
            const CircularProgressIndicator(),
            const SizedBox(width: 16),
            Expanded(child: Text(label)),
          ],
        ),
      ),
    );
  }
}

class _ErrorCard extends StatelessWidget {
  final String message;

  const _ErrorCard({required this.message});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Something went wrong',
              style: theme.textTheme.titleMedium,
            ),
            const SizedBox(height: 8),
            Text(message, style: theme.textTheme.bodyMedium),
          ],
        ),
      ),
    );
  }
}
