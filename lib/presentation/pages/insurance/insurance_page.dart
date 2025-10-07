import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class InsurancePage extends ConsumerWidget {
  const InsurancePage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);

    return DefaultTabController(
      length: 3,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Insurance'),
          backgroundColor: theme.colorScheme.primary,
          foregroundColor: theme.colorScheme.onPrimary,
          bottom: const TabBar(
            tabs: [
              Tab(text: 'Policies'),
              Tab(text: 'Claims'),
              Tab(text: 'Companies'),
            ],
          ),
        ),
        body: const TabBarView(
          children: [
            _InsurancePlaceholder(
              heading: 'Policies',
              message:
                  'Insurance policy management is currently handled in the web admin dashboard. Please use the web app for full access.',
            ),
            _InsurancePlaceholder(
              heading: 'Claims',
              message:
                  'Submitting and tracking insurance claims is supported on the web platform. Talk to your administrator if you need assistance.',
            ),
            _InsurancePlaceholder(
              heading: 'Companies',
              message:
                  'Carrier directories and enrollment workflows are not yet available in the mobile app.',
            ),
          ],
        ),
      ),
    );
  }
}

class _InsurancePlaceholder extends StatelessWidget {
  final String heading;
  final String message;

  const _InsurancePlaceholder({required this.heading, required this.message});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Padding(
      padding: const EdgeInsets.all(24),
      child: Center(
        child: Card(
          elevation: 0,
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  Icons.info_outline,
                  size: 42,
                  color: theme.colorScheme.primary,
                ),
                const SizedBox(height: 16),
                Text(
                  heading,
                  style: theme.textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 12),
                Text(
                  message,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: theme.colorScheme.onSurface.withOpacity(0.7),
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
}
